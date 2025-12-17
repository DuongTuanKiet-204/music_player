import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart' hide PlaylistModel;
import 'package:provider/provider.dart';

import '../models/playlist_model.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../services/playlist_service.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final PlaylistModel playlist;

  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  final OnAudioQuery _query = OnAudioQuery();
  final PlaylistService _svc = PlaylistService();

  bool _loading = true;
  bool _hasPermission = true;

  PlaylistModel? _p;
  List<AppSong> _songs = const [];

  @override
  void initState() {
    super.initState();
    _p = widget.playlist;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _hasPermission = true;
    });

    final ok = await _query.permissionsRequest();
    if (!ok) {
      setState(() {
        _hasPermission = false;
        _loading = false;
      });
      return;
    }

    final allPlaylists = await _svc.getPlaylists();
    final p = allPlaylists.firstWhere(
          (e) => e.playlistId == widget.playlist.playlistId,
      orElse: () => widget.playlist,
    );

    final ids = p.trackIds.toSet();
    if (ids.isEmpty) {
      setState(() {
        _p = p;
        _songs = const [];
        _loading = false;
      });
      return;
    }

    final raw = await _query.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    final map = <int, AppSong>{};
    for (final s in raw) {
      final a = AppSong.fromAudioQuery(s);
      map[a.id] = a;
    }

    final out = <AppSong>[];
    for (final id in p.trackIds) {
      final s = map[id];
      if (s != null) out.add(s);
    }

    setState(() {
      _p = p;
      _songs = out;
      _loading = false;
    });
  }

  Future<void> _remove(int songId) async {
    final p = _p;
    if (p == null) return;
    await _svc.removeSong(p.playlistId, songId);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(p?.title ?? 'Playlist'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : !_hasPermission
                ? Center(
              child: ElevatedButton(
                onPressed: _load,
                child: const Text('Grant permission & retry'),
              ),
            )
                : _songs.isEmpty
                ? const Center(
              child: Text('No songs in this playlist',
                  style: TextStyle(color: Colors.white60)),
            )
                : ListView.separated(
              itemCount: _songs.length,
              separatorBuilder: (_, __) =>
              const Divider(height: 1, color: Colors.white12),
              itemBuilder: (context, i) {
                final s = _songs[i];
                return Dismissible(
                  key: ValueKey('${p?.playlistId}-${s.id}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => _remove(s.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 18),
                    color: Colors.redAccent.withOpacity(0.25),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    leading: const Icon(Icons.queue_music, color: Colors.white54),
                    title: Text(
                      s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      s.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    trailing: IconButton(
                      onPressed: () => _remove(s.id),
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Colors.white70),
                    ),
                    onTap: () =>
                        context.read<AudioProvider>().setQueueAndPlay(_songs, i),
                  ),
                );
              },
            ),
          ),
          Consumer<AudioProvider>(
            builder: (context, a, _) =>
            a.nowPlaying == null ? const SizedBox.shrink() : const MiniPlayer(),
          ),
        ],
      ),
    );
  }
}
