import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class PlayButton extends StatelessWidget {
  final AudioPlayer player;

  const PlayButton({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: player.playingStream,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data ?? false;

        return ElevatedButton(
          onPressed: () {
            if (isPlaying) {
              player.stop();
            } else {
              player.play();
            }
          },
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(10),
          ),
          child: Icon(
            isPlaying ? Icons.stop : Icons.play_arrow,
            size: 32,
            color: Colors.purple,
          ),
        );
      },
    );
  }
}
