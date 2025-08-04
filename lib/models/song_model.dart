class Song {
  final String title;
  final String file;
  final String picture;
  final String artist;

  Song({
    required this.title,
    required this.file,
    required this.picture,
    required this.artist,
  });
}

class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData(this.position, this.bufferedPosition, this.duration);
}
