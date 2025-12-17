import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _kLastSongId = 'last_song_id';
  static const _kLastPosMs = 'last_pos_ms';
  static const _kShuffle = 'pref_shuffle';
  static const _kRepeat = 'pref_repeat';
  static const _kVolume = 'pref_volume';
  static const _kSpeed = 'pref_speed';
  static const _kRecent = 'recent_song_ids';

  Future<void> setLastSong(int id) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kLastSongId, id);
  }

  Future<int?> getLastSong() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_kLastSongId);
  }

  Future<void> setLastPositionMs(int ms) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kLastPosMs, ms);
  }

  Future<int> getLastPositionMs() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_kLastPosMs) ?? 0;
  }

  Future<void> setShuffle(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kShuffle, v);
  }

  Future<bool> getShuffle() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kShuffle) ?? false;
  }

  Future<void> setRepeat(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kRepeat, v);
  }

  Future<int> getRepeat() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_kRepeat) ?? 0;
  }

  Future<void> setVolume(double v) async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble(_kVolume, v);
  }

  Future<double> getVolume() async {
    final p = await SharedPreferences.getInstance();
    return p.getDouble(_kVolume) ?? 1.0;
  }

  Future<void> setSpeed(double v) async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble(_kSpeed, v);
  }

  Future<double> getSpeed() async {
    final p = await SharedPreferences.getInstance();
    return p.getDouble(_kSpeed) ?? 1.0;
  }

  Future<List<int>> getRecentIds() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList(_kRecent) ?? const [];
    return raw.map((e) => int.tryParse(e) ?? -1).where((e) => e >= 0).toList();
  }

  Future<void> pushRecent(int songId, {int limit = 30}) async {
    final p = await SharedPreferences.getInstance();
    final list = (p.getStringList(_kRecent) ?? const []).toList();
    final s = songId.toString();
    list.remove(s);
    list.insert(0, s);
    if (list.length > limit) list.removeRange(limit, list.length);
    await p.setStringList(_kRecent, list);
  }
}
