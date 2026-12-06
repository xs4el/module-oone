class Song {
  final int id;
  final String title;
  final String artist;
  final String image;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.image,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      artist: json['artist'] ?? '',
      image: json['image'] ?? '',
    );
  }
}
