import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/playlist_model.dart';

class PlaylistService {
  static const String _key = 'playlists';

  Future<List<PlaylistModel>> getPlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) return const [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];

    return decoded
        .whereType<Map>()
        .map((e) => PlaylistModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _saveAll(List<PlaylistModel> playlists) async {
    final prefs = await SharedPreferences.getInstance();
    final data = playlists.map((e) => e.toJson()).toList();
    await prefs.setString(_key, jsonEncode(data));
  }

  Future<void> createPlaylist(String name) async {
    final title = name.trim();
    if (title.isEmpty) return;

    final list = await getPlaylists();
    final p = PlaylistModel(
      playlistId: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      trackIds: const [],
    );

    await _saveAll([...list, p]);
  }

  Future<void> renamePlaylist(String playlistId, String newName) async {
    final title = newName.trim();
    if (title.isEmpty) return;

    final list = await getPlaylists();
    final updated = list.map((p) {
      if (p.playlistId != playlistId) return p;
      return p.copyWith(title: title);
    }).toList();

    await _saveAll(updated);
  }

  Future<void> deletePlaylist(String playlistId) async {
    final list = await getPlaylists();
    await _saveAll(list.where((e) => e.playlistId != playlistId).toList());
  }

  Future<void> addSong(String playlistId, int songId) async {
    final list = await getPlaylists();
    final updated = list.map((p) {
      if (p.playlistId != playlistId) return p;
      if (p.trackIds.contains(songId)) return p;
      return p.copyWith(trackIds: [...p.trackIds, songId]);
    }).toList();

    await _saveAll(updated);
  }

  Future<void> removeSong(String playlistId, int songId) async {
    final list = await getPlaylists();
    final updated = list.map((p) {
      if (p.playlistId != playlistId) return p;
      return p.copyWith(trackIds: p.trackIds.where((id) => id != songId).toList());
    }).toList();

    await _saveAll(updated);
  }
}
