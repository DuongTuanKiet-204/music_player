import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/song_model.dart';
import '../services/prefs_service.dart';

class AudioProvider extends ChangeNotifier {
  final AudioPlayer _engine = AudioPlayer();
  final PrefsService _prefs = PrefsService();

  List<AppSong> _queue = const [];
  int _cursor = 0;

  bool _inited = false;

  bool get isPlaying => _engine.playing;
  bool get isShuffleOn => _engine.shuffleModeEnabled;
  LoopMode get repeatMode => _engine.loopMode;

  Duration get currentPosition => _engine.position;
  Duration get totalDuration => _engine.duration ?? Duration.zero;

  double get volume => _engine.volume;
  double get speed => _engine.speed;

  AppSong? get nowPlaying =>
      (_queue.isNotEmpty && _cursor >= 0 && _cursor < _queue.length) ? _queue[_cursor] : null;

  Future<void> init() async {
    if (_inited) return;
    _inited = true;

    final sh = await _prefs.getShuffle();
    final rep = await _prefs.getRepeat();
    final vol = await _prefs.getVolume();
    final spd = await _prefs.getSpeed();

    await _engine.setShuffleModeEnabled(sh);
    await _engine.setLoopMode(_intToLoopMode(rep));
    await _engine.setVolume(vol.clamp(0.0, 1.0));
    await _engine.setSpeed(spd.clamp(0.5, 2.0));

    _engine.positionStream.listen((d) async {
      final s = nowPlaying;
      if (s == null) return;
      await _prefs.setLastPositionMs(d.inMilliseconds);
    });

    notifyListeners();
  }

  LoopMode _intToLoopMode(int v) {
    if (v == 1) return LoopMode.one;
    if (v == 2) return LoopMode.all;
    return LoopMode.off;
  }

  int _loopModeToInt(LoopMode m) {
    if (m == LoopMode.one) return 1;
    if (m == LoopMode.all) return 2;
    return 0;
  }

  Future<void> restoreLastFromLibrary(List<AppSong> library) async {
    await init();

    final lastId = await _prefs.getLastSong();
    if (lastId == null) return;

    final idx = library.indexWhere((e) => e.id == lastId);
    if (idx < 0) return;

    final u = library[idx].uri;
    if (u == null || u.trim().isEmpty) return;

    _queue = List<AppSong>.from(library);
    _cursor = idx;

    await _engine.setAudioSource(AudioSource.uri(Uri.parse(u)));

    final ms = await _prefs.getLastPositionMs();
    if (ms > 0) {
      await _engine.seek(Duration(milliseconds: ms));
    }

    await _engine.pause();
    notifyListeners();
  }

  Future<void> setQueueAndPlay(List<AppSong> songs, int startIndex) async {
    await init();
    if (songs.isEmpty) return;

    final i = startIndex.clamp(0, songs.length - 1);
    final u = songs[i].uri;
    if (u == null || u.trim().isEmpty) return;

    _queue = List<AppSong>.from(songs);
    _cursor = i;

    await _engine.setAudioSource(AudioSource.uri(Uri.parse(u)));
    await _engine.play();

    await _prefs.setLastSong(songs[i].id);
    await _prefs.setLastPositionMs(0);
    await _prefs.pushRecent(songs[i].id);

    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    await init();
    _engine.playing ? await _engine.pause() : await _engine.play();
    notifyListeners();
  }

  Future<void> playNext() async {
    await init();
    if (_queue.isEmpty) return;

    final i = (_cursor + 1).clamp(0, _queue.length - 1);
    if (i == _cursor) return;
    await setQueueAndPlay(_queue, i);
  }

  Future<void> playPrevious() async {
    await init();
    if (_queue.isEmpty) return;

    final i = (_cursor - 1).clamp(0, _queue.length - 1);
    if (i == _cursor) return;
    await setQueueAndPlay(_queue, i);
  }

  Future<void> seekTo(Duration d) async {
    await init();
    await _engine.seek(d);
    await _prefs.setLastPositionMs(d.inMilliseconds);
    notifyListeners();
  }

  Future<void> toggleShuffle() async {
    await init();
    await _engine.setShuffleModeEnabled(!_engine.shuffleModeEnabled);
    await _prefs.setShuffle(_engine.shuffleModeEnabled);
    notifyListeners();
  }

  Future<void> cycleRepeatMode() async {
    await init();
    final m = _engine.loopMode;
    final next = m == LoopMode.off ? LoopMode.one : (m == LoopMode.one ? LoopMode.all : LoopMode.off);
    await _engine.setLoopMode(next);
    await _prefs.setRepeat(_loopModeToInt(next));
    notifyListeners();
  }

  Future<void> setVolume(double v) async {
    await init();
    final nv = v.clamp(0.0, 1.0);
    await _engine.setVolume(nv);
    await _prefs.setVolume(nv);
    notifyListeners();
  }

  Future<void> setSpeed(double v) async {
    await init();
    final ns = v.clamp(0.5, 2.0);
    await _engine.setSpeed(ns);
    await _prefs.setSpeed(ns);
    notifyListeners();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }
}
