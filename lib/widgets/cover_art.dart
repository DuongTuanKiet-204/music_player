import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

class CoverArt extends StatelessWidget {
  final int songId;
  final double size;
  final double radius;

  const CoverArt({
    super.key,
    required this.songId,
    this.size = 56,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: QueryArtworkWidget(
          id: songId,
          type: ArtworkType.AUDIO,
          artworkFit: BoxFit.cover,
          nullArtworkWidget: Container(
            color: Colors.white10,
            alignment: Alignment.center,
            child: const Icon(Icons.music_note, color: Colors.white38, size: 28),
          ),
        ),
      ),
    );
  }
}
