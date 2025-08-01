class Song {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String albumId;
  final String albumName;
  final String coverUrl;
  final String songUrl;
  final Duration duration;
  final bool isFavorite;

  Song({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.albumId,
    required this.albumName,
    required this.coverUrl,
    required this.songUrl,
    required this.duration,
    this.isFavorite = false,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      title: json['title'],
      artistId: json['artist_id'],
      artistName: json['artist_name'],
      albumId: json['album_id'],
      albumName: json['album_name'],
      coverUrl: json['cover_url'],
      songUrl: json['song_url'],
      duration: Duration(seconds: json['duration_seconds']),
      isFavorite: json['is_favorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist_id': artistId,
      'artist_name': artistName,
      'album_id': albumId,
      'album_name': albumName,
      'cover_url': coverUrl,
      'song_url': songUrl,
      'duration_seconds': duration.inSeconds,
      'is_favorite': isFavorite,
    };
  }
}
