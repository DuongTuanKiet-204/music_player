import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/audio_provider.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key});

  String _mmss(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();

    final dur = audio.totalDuration;
    final pos = audio.currentPosition;

    final max = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
    final val = pos.inMilliseconds.clamp(0, dur.inMilliseconds).toDouble();

    return Column(
      children: [
        Slider(
          min: 0,
          max: max,
          value: val,
          onChanged: (v) => audio.seekTo(Duration(milliseconds: v.toInt())),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_mmss(pos), style: const TextStyle(color: Colors.white60, fontSize: 12)),
              Text(_mmss(dur), style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
