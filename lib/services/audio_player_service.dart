import 'package:just_audio/just_audio.dart';
import 'package:music_play_list/data/song_data.dart';
import 'package:music_play_list/models/song_model.dart';
import 'package:rxdart/rxdart.dart';

class AudioPlayerService {
  final AudioPlayer player = AudioPlayer();

  final List<Song> songs = songData;
  String? currentlyPlaying;

  final BehaviorSubject<Song?> _currentSongController =
      BehaviorSubject<Song?>.seeded(null);

  AudioPlayer get usePlayer => player;

  Stream<Song?> get currentSongStream => _currentSongController.stream;

  Future<void> playSong(String assetPath) async {
    try {
      currentlyPlaying = assetPath;
      await player.setAsset(assetPath);
      final currentSong = getCurrentSong();
      _currentSongController.add(currentSong);
      await player.play();
    } catch (e) {
      rethrow;
    }
  }

  void stop() => player.stop();
  void seek(Duration position) => player.seek(position);

  void pause() => player.pause();
  void resume() => player.play();

  Stream<bool> get isPlayingStream => player.playingStream;

  Stream<PositionData> get positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
        player.positionStream,
        player.bufferedPositionStream,
        player.durationStream,
        (position, bufferedPosition, duration) =>
            PositionData(position, bufferedPosition, duration ?? Duration.zero),
      );

  Song? getCurrentSong() {
    if (currentlyPlaying == null) return null;
    return songs.firstWhere(
      (song) => song.file == currentlyPlaying,
      orElse: () => songs.first,
    );
  }

  Future<void> playNextSong() async {
    if (currentlyPlaying == null) return;

    final currentIndex = songs.indexWhere((s) => s.file == currentlyPlaying);
    final nextIndex = (currentIndex + 1) % songs.length;
    await playSong(songs[nextIndex].file);
  }

  Future<void> playPreviousSong() async {
    if (currentlyPlaying == null) return;

    final currentIndex = songs.indexWhere((s) => s.file == currentlyPlaying);
    final prevIndex = (currentIndex - 1 + songs.length) % songs.length;
    await playSong(songs[prevIndex].file);
  }

  void dispose() {
    _currentSongController.close();
    player.dispose();
  }
}
