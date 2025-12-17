import 'package:on_audio_query/on_audio_query.dart';

class AppSong {
  final int id;
  final String title;
  final String artist;
  final String? uri;

  final String album;
  final int durationMs;
  final int dateAdded;

  const AppSong({
    required this.id,
    required this.title,
    required this.artist,
    required this.uri,
    this.album = 'Unknown Album',
    this.durationMs = 0,
    this.dateAdded = 0,
  });

  factory AppSong.fromAudioQuery(SongModel m) {
    final a = (m.artist ?? '').trim();
    final al = (m.album ?? '').trim();
    return AppSong(
      id: m.id,
      title: m.title,
      artist: a.isEmpty ? 'Unknown Artist' : a,
      uri: m.uri,
      album: al.isEmpty ? 'Unknown Album' : al,
      durationMs: m.duration ?? 0,
      dateAdded: m.dateAdded ?? 0,
    );
  }
}
