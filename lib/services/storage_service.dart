import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _kLastSongId = 'last_song';

  Future<void> setLastSongId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastSongId, id);
  }

  Future<String?> getLastSongId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLastSongId);
  }
}
