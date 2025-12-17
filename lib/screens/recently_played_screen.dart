import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../services/prefs_service.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';

class RecentlyPlayedScreen extends StatefulWidget {
  const RecentlyPlayedScreen({super.key});

  @override
  State<RecentlyPlayedScreen> createState() => _RecentlyPlayedScreenState();
}

class _RecentlyPlayedScreenState extends State<RecentlyPlayedScreen> {
  final OnAudioQuery _query = OnAudioQuery();
  final PrefsService _prefs = PrefsService();

  bool _loading = true;
  bool _hasPermission = true;
  String? _error;

  List<AppSong> _songs = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _hasPermission = true;
      _error = null;
    });

    try {
      // ✅ CHỈ CHECK, KHÔNG request (để tránh crash "Reply already submitted")
      final ok = await _query.permissionsStatus();
      if (!ok) {
        if (!mounted) return;
        setState(() {
          _hasPermission = false;
          _loading = false;
        });
        return;
      }

      final ids = await _prefs.getRecentIds();
      if (ids.isEmpty) {
        if (!mounted) return;
        setState(() {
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
      for (final id in ids) {
        final s = map[id];
        if (s != null) out.add(s);
      }

      if (!mounted) return;
      setState(() {
        _songs = out;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Recently Played'),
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
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Permission required.\nPlease allow Music/Audio access in Settings, then reopen this screen.',
                      style: TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => openAppSettings(),
                      child: const Text('Open App Settings'),
                    ),
                  ],
                ),
              ),
            )
                : _error != null
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
            )
                : _songs.isEmpty
                ? const Center(
              child: Text(
                'No recently played songs',
                style: TextStyle(color: Colors.white60),
              ),
            )
                : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _songs.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  color: Colors.white12,
                ),
                itemBuilder: (context, i) => SongTile(
                  song: _songs[i],
                  onTap: () => context
                      .read<AudioProvider>()
                      .setQueueAndPlay(_songs, i),
                ),
              ),
            ),
          ),
          Consumer<AudioProvider>(
            builder: (context, p, _) =>
            p.nowPlaying == null ? const SizedBox.shrink() : const MiniPlayer(),
          ),
        ],
      ),
    );
  }
}
