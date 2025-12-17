import 'package:shared_preferences/shared_preferences.dart';

class PlaybackStateService {
  static const String _kLastSong = 'last_song';
  static const String _kLastPos = 'last_position';
  static const String _kShuffle = 'shuffle';
  static const String _kRepeat = 'repeat';

  Future<void> saveState({
    required int songId,
    required int positionMs,
    required bool shuffleEnabled,
    required int repeatMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLastSong, songId);
    await prefs.setInt(_kLastPos, positionMs);
    await prefs.setBool(_kShuffle, shuffleEnabled);
    await prefs.setInt(_kRepeat, repeatMode);
  }

  Future<Map<String, dynamic>> readState() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'songId': prefs.getInt(_kLastSong),
      'positionMs': prefs.getInt(_kLastPos) ?? 0,
      'shuffleEnabled': prefs.getBool(_kShuffle) ?? false,
      'repeatMode': prefs.getInt(_kRepeat) ?? 0,
    };
  }
}
