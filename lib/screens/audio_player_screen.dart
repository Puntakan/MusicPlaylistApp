import 'package:flutter/material.dart';
import 'package:music_play_list/models/song_model.dart';
import '../services/audio_player_service.dart';
import '../utils/duration_formatter.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  State<AudioPlayerScreen> createState() => AudioPlayerScreenState();
}

class AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioPlayerService audioService = AudioPlayerService();

  @override
  void initState() {
    super.initState();

    audioService.player.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        audioService.playNextSong();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    audioService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final songs = audioService.songs;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: CircleAvatar(
                    backgroundImage: AssetImage(
                      "assets/picture/playlist_avatar.jpg",
                    ),
                  ),
                ),
              ),
              const Center(
                child: Text(
                  'My Playlist',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<bool>(
                stream: audioService.isPlayingStream,
                builder: (context, snapshot) {
                  final isPlaying = snapshot.data ?? false;

                  return ListView.builder(
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      final song = songs[index];
                      final isCurrentSong =
                          audioService.currentlyPlaying == song.file;
                      final isPlayingNow = isCurrentSong && isPlaying;

                      return ListTile(
                        leading: Stack(
                          alignment: Alignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: ColorFiltered(
                                colorFilter: isPlayingNow
                                    ? const ColorFilter.mode(
                                        Color.fromARGB(255, 113, 113, 113),
                                        BlendMode.multiply,
                                      )
                                    : const ColorFilter.mode(
                                        Colors.transparent,
                                        BlendMode.multiply,
                                      ),
                                child: Image.asset(
                                  song.picture,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            if (isPlayingNow)
                              Image.asset(
                                'assets/gif/sound_animation.gif',
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                          ],
                        ),
                        title: Text(
                          song.title,
                          style: TextStyle(
                            color: isCurrentSong ? Colors.purple : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          song.artist,
                          style: TextStyle(
                            color: isCurrentSong
                                ? Colors.purpleAccent
                                : Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Icon(
                          isPlayingNow ? Icons.stop : Icons.play_arrow,
                          color: isCurrentSong ? Colors.purple : Colors.white,
                        ),
                        onTap: () async {
                          if (isCurrentSong) {
                            if (audioService.player.playing) {
                              audioService.pause();
                            } else {
                              audioService.resume();
                            }
                          } else {
                            await audioService.playSong(song.file);
                            setState(() {});
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),

            StreamBuilder<Song?>(
              stream: audioService.currentSongStream,
              builder: (context, currentSongSnapshot) {
                if (!currentSongSnapshot.hasData ||
                    currentSongSnapshot.data == null) {
                  return const SizedBox.shrink();
                }

                return StreamBuilder<PositionData>(
                  stream: audioService.positionDataStream,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox.shrink();

                    final positionData = snapshot.data!;
                    final duration = positionData.duration;
                    final position = positionData.position;

                    return Column(
                      children: [
                        Slider(
                          min: 0.0,
                          max: duration.inMilliseconds.toDouble(),
                          value: position.inMilliseconds
                              .clamp(0, duration.inMilliseconds)
                              .toDouble(),
                          activeColor: Colors.purple,
                          onChanged: (value) {
                            audioService.seek(
                              Duration(milliseconds: value.toInt()),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 25.0,
                            right: 25.0,
                            bottom: 20.0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formatDuration(position),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.skip_previous,
                                      color: Colors.white,
                                    ),
                                    iconSize: 36,
                                    onPressed: () async {
                                      await audioService.playPreviousSong();
                                      setState(() {});
                                    },
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      shape: const CircleBorder(),
                                      padding: const EdgeInsets.all(10),
                                    ),
                                    onPressed: () {
                                      if (audioService.player.playing) {
                                        audioService.pause();
                                      } else {
                                        audioService.resume();
                                      }
                                      setState(() {});
                                    },
                                    child: Icon(
                                      audioService.player.playing
                                          ? Icons.stop
                                          : Icons.play_arrow,
                                      size: 32,
                                      color: Colors.purple,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.skip_next,
                                      color: Colors.white,
                                    ),
                                    iconSize: 36,
                                    onPressed: () async {
                                      await audioService.playNextSong();
                                      setState(() {});
                                    },
                                  ),
                                ],
                              ),
                              Text(
                                formatDuration(duration),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
