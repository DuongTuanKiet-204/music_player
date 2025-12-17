import 'package:flutter/material.dart';
import '../models/song_model.dart';
import '../services/favorite_service.dart';
import '../services/playlist_service.dart';
import 'cover_art.dart';

class SongTile extends StatefulWidget {
  final AppSong song;
  final VoidCallback onTap;

  const SongTile({super.key, required this.song, required this.onTap});

  @override
  State<SongTile> createState() => _SongTileState();
}

class _SongTileState extends State<SongTile> {
  final FavoriteService _fav = FavoriteService();
  final PlaylistService _pls = PlaylistService();

  late Future<bool> _favFuture;
  bool _busyFav = false;

  @override
  void initState() {
    super.initState();
    _favFuture = _fav.isFavorite(widget.song.id);
  }

  Future<void> _toggleFav() async {
    if (_busyFav) return;
    setState(() => _busyFav = true);

    await _fav.toggleFavorite(widget.song.id);
    final latest = await _fav.isFavorite(widget.song.id);

    if (!mounted) return;
    setState(() {
      _favFuture = Future.value(latest);
      _busyFav = false;
    });
  }

  Future<void> _openPlaylistSheet() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            Future<void> refresh() async => setModal(() {});

            return Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 46,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Add to playlist',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          final ctl = TextEditingController();
                          final name = await showDialog<String>(
                            context: context,
                            builder: (dctx) => AlertDialog(
                              backgroundColor: const Color(0xFF1E1E1E),
                              title: const Text(
                                'New playlist',
                                style: TextStyle(color: Colors.white),
                              ),
                              content: TextField(
                                controller: ctl,
                                autofocus: true,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: 'Playlist name',
                                  hintStyle: TextStyle(color: Colors.white54),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dctx),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(dctx, ctl.text.trim()),
                                  child: const Text('Create'),
                                ),
                              ],
                            ),
                          );

                          if (name == null || name.isEmpty) return;
                          await _pls.createPlaylist(name);
                          await refresh();
                        },
                        icon: const Icon(Icons.add, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FutureBuilder(
                    future: _pls.getPlaylists(),
                    builder: (context, snap) {
                      final data = snap.data ?? const [];
                      if (snap.connectionState != ConnectionState.done) {
                        return const Padding(
                          padding: EdgeInsets.all(18),
                          child: CircularProgressIndicator(),
                        );
                      }
                      if (data.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(18),
                          child: Text('No playlists yet', style: TextStyle(color: Colors.white60)),
                        );
                      }

                      return Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: data.length,
                          separatorBuilder: (_, __) =>
                          const Divider(height: 1, color: Colors.white12),
                          itemBuilder: (context, i) {
                            final p = data[i];
                            final has = p.trackIds.contains(widget.song.id);

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(p.title, style: const TextStyle(color: Colors.white)),
                              subtitle: Text(
                                '${p.trackIds.length} songs',
                                style: const TextStyle(color: Colors.white60, fontSize: 12),
                              ),
                              trailing: Icon(
                                has ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                                color: has ? const Color(0xFF1DB954) : Colors.white54,
                              ),
                              onTap: () async {
                                if (has) {
                                  await _pls.removeSong(p.playlistId, widget.song.id);
                                } else {
                                  await _pls.addSong(p.playlistId, widget.song.id);
                                }
                                await refresh();
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.song;

    return ListTile(
      onTap: widget.onTap,
      onLongPress: _openPlaylistSheet,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: CoverArt(songId: s.id, size: 52, radius: 10),
      title: Text(
        s.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        s.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white60, fontSize: 12),
      ),
      trailing: FutureBuilder<bool>(
        future: _favFuture,
        builder: (context, snap) {
          final isFav = snap.data ?? false;
          return IconButton(
            onPressed: _busyFav ? null : _toggleFav,
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? Colors.redAccent : Colors.white54,
            ),
          );
        },
      ),
    );
  }
}
