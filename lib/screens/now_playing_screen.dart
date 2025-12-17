import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import '../widgets/player_controls.dart';
import '../widgets/progress_bar.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final song = audio.nowPlaying;

    if (song == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF121212),
        body: Center(child: Text('No song playing', style: TextStyle(color: Colors.white70))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('Now Playing'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.music_note, color: Colors.white38, size: 96),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      song.title,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      song.artist,
                      style: const TextStyle(color: Colors.white60, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const ProgressBar(),
              const SizedBox(height: 10),
              _VolumeSpeedBar(
                volume: audio.volume,
                speed: audio.speed,
                onVolume: audio.setVolume,
                onSpeed: audio.setSpeed,
              ),
              const SizedBox(height: 10),
              const PlayerControls(),
            ],
          ),
        ),
      ),
    );
  }
}

class _VolumeSpeedBar extends StatelessWidget {
  final double volume;
  final double speed;
  final ValueChanged<double> onVolume;
  final ValueChanged<double> onSpeed;

  const _VolumeSpeedBar({
    required this.volume,
    required this.speed,
    required this.onVolume,
    required this.onSpeed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.volume_down_rounded, color: Colors.white70),
            Expanded(
              child: Slider(
                min: 0,
                max: 1,
                value: volume.clamp(0.0, 1.0),
                onChanged: onVolume,
              ),
            ),
            const Icon(Icons.volume_up_rounded, color: Colors.white70),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SpeedChip(v: 0.75, cur: speed, onTap: onSpeed),
            const SizedBox(width: 8),
            _SpeedChip(v: 1.0, cur: speed, onTap: onSpeed),
            const SizedBox(width: 8),
            _SpeedChip(v: 1.25, cur: speed, onTap: onSpeed),
            const SizedBox(width: 8),
            _SpeedChip(v: 1.5, cur: speed, onTap: onSpeed),
          ],
        ),
      ],
    );
  }
}

class _SpeedChip extends StatelessWidget {
  final double v;
  final double cur;
  final ValueChanged<double> onTap;

  const _SpeedChip({required this.v, required this.cur, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final selected = (cur - v).abs() < 0.06;
    return InkWell(
      onTap: () => onTap(v),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1DB954) : Colors.white10,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '${v}x',
          style: TextStyle(color: selected ? Colors.black : Colors.white70, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
