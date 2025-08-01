import 'song.dart';

class Album {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String coverUrl;
  final String releaseDate;
  final List<Song> songs;

  Album({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.coverUrl,
    required this.releaseDate,
    required this.songs,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    List<Song> songsList = [];
    if (json['songs'] != null) {
      songsList = (json['songs'] as List)
          .map((songJson) => Song.fromJson(songJson))
          .toList();
    }

    return Album(
      id: json['id'],
      title: json['title'],
      artistId: json['artist_id'],
      artistName: json['artist_name'],
      coverUrl: json['cover_url'],
      releaseDate: json['release_date'],
      songs: songsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist_id': artistId,
      'artist_name': artistName,
      'cover_url': coverUrl,
      'release_date': releaseDate,
      'songs': songs.map((song) => song.toJson()).toList(),
    };
  }
}
