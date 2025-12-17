import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const String _key = 'favorite_song_ids';

  Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key)?.map(int.parse).toList() ?? [];
  }

  Future<bool> isFavorite(int songId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key)?.contains(songId.toString()) ?? false;
  }

  Future<void> toggleFavorite(int songId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    final s = songId.toString();
    if (list.contains(s)) {
      list.remove(s);
    } else {
      list.add(s);
    }

    await prefs.setStringList(_key, list);
  }
}
