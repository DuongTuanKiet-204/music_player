import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';
import '../services/prefs_service.dart';

class AudioProvider extends ChangeNotifier {
  final AudioPlayer _engine = AudioPlayer();
  final PrefsService _prefs = PrefsService();

  List<AppSong> _queue = const [];
  int _cursor = 0;

  Timer? _saveTimer;

  bool get isPlaying => _engine.playing;
  bool get isShuffleOn => _engine.shuffleModeEnabled;
  LoopMode get repeatMode => _engine.loopMode;

  Duration get currentPosition => _engine.position;
  Duration get totalDuration => _engine.duration ?? Duration.zero;

  double get volume => _engine.volume;
  double get speed => _engine.speed;

  Stream<Duration> get positionStream => _engine.positionStream;
  Stream<Duration?> get durationStream => _engine.durationStream;
  Stream<bool> get playingStream => _engine.playingStream;

  AppSong? get nowPlaying =>
      (_queue.isNotEmpty && _cursor >= 0 && _cursor < _queue.length) ? _queue[_cursor] : null;

  Future<void> init() async {
    final sh = await _prefs.getShuffle();
    final rp = await _prefs.getRepeat();
    final vol = await _prefs.getVolume();
    final sp = await _prefs.getSpeed();

    await _engine.setShuffleModeEnabled(sh);
    await _engine.setLoopMode(_repeatFromInt(rp));
    await _engine.setVolume(vol.clamp(0.0, 1.0));
    await _engine.setSpeed(sp.clamp(0.5, 2.0));

    _saveTimer?.cancel();
    _saveTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final s = nowPlaying;
      if (s == null) return;
      await _prefs.setLastSong(s.id);
      await _prefs.setLastPositionMs(_engine.position.inMilliseconds);
    });
  }

  Future<void> setQueueAndPlay(List<AppSong> songs, int startIndex) async {
    if (songs.isEmpty) return;

    final safeIndex = startIndex.clamp(0, songs.length - 1);
    final song = songs[safeIndex];
    final u = song.uri;
    if (u == null || u.trim().isEmpty) return;

    _queue = List<AppSong>.from(songs);
    _cursor = safeIndex;

    await _engine.setAudioSource(AudioSource.uri(Uri.parse(u)));
    await _engine.play();

    await _prefs.setLastSong(song.id);
    await _prefs.pushRecent(song.id);

    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (_engine.playing) {
      await _engine.pause();
    } else {
      await _engine.play();
    }
    notifyListeners();
  }

  Future<void> playNext() async {
    if (_queue.isEmpty) return;
    final nextIndex = (_cursor + 1).clamp(0, _queue.length - 1);
    if (nextIndex == _cursor) return;
    await setQueueAndPlay(_queue, nextIndex);
  }

  Future<void> playPrevious() async {
    if (_queue.isEmpty) return;
    final prevIndex = (_cursor - 1).clamp(0, _queue.length - 1);
    if (prevIndex == _cursor) return;
    await setQueueAndPlay(_queue, prevIndex);
  }

  Future<void> toggleShuffle() async {
    final v = !_engine.shuffleModeEnabled;
    await _engine.setShuffleModeEnabled(v);
    await _prefs.setShuffle(v);
    notifyListeners();
  }

  Future<void> cycleRepeatMode() async {
    final m = _engine.loopMode;
    final next = m == LoopMode.off ? LoopMode.one : (m == LoopMode.one ? LoopMode.all : LoopMode.off);
    await _engine.setLoopMode(next);
    await _prefs.setRepeat(_repeatToInt(next));
    notifyListeners();
  }

  Future<void> seekTo(Duration position) async {
    await _engine.seek(position);
  }

  Future<void> setVolume(double v) async {
    final nv = v.clamp(0.0, 1.0);
    await _engine.setVolume(nv);
    await _prefs.setVolume(nv);
    notifyListeners();
  }

  Future<void> setSpeed(double v) async {
    final ns = v.clamp(0.5, 2.0);
    await _engine.setSpeed(ns);
    await _prefs.setSpeed(ns);
    notifyListeners();
  }

  LoopMode _repeatFromInt(int v) {
    if (v == 1) return LoopMode.one;
    if (v == 2) return LoopMode.all;
    return LoopMode.off;
  }

  int _repeatToInt(LoopMode m) {
    if (m == LoopMode.one) return 1;
    if (m == LoopMode.all) return 2;
    return 0;
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _engine.dispose();
    super.dispose();
  }
}
