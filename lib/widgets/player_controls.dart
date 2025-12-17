import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../providers/audio_provider.dart';

class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();

    final repeatOn = audio.repeatMode != LoopMode.off;
    final repeatIcon = audio.repeatMode == LoopMode.one
        ? Icons.repeat_one_rounded
        : Icons.repeat_rounded;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: audio.toggleShuffle,
          icon: Icon(
            Icons.shuffle_rounded,
            color: audio.isShuffleOn ? const Color(0xFF1DB954) : Colors.white70,
          ),
        ),
        IconButton(
          onPressed: audio.playPrevious,
          icon: const Icon(Icons.skip_previous_rounded, color: Colors.white),
        ),
        Container(
          width: 68,
          height: 68,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: const BoxDecoration(
            color: Color(0xFF1DB954),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            iconSize: 42,
            onPressed: audio.togglePlayPause,
            icon: Icon(
              audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.black,
            ),
          ),
        ),
        IconButton(
          onPressed: audio.playNext,
          icon: const Icon(Icons.skip_next_rounded, color: Colors.white),
        ),
        IconButton(
          onPressed: audio.cycleRepeatMode,
          icon: Icon(
            repeatIcon,
            color: repeatOn ? const Color(0xFF1DB954) : Colors.white70,
          ),
        ),
      ],
    );
  }
}
