import 'song.dart';

class Playlist {
  final String id;
  final String name;
  final String description;
  final String coverUrl;
  final String createdBy;
  final List<Song> songs;
  final bool isUserPlaylist;

  Playlist({
    required this.id,
    required this.name,
    required this.description,
    required this.coverUrl,
    required this.createdBy,
    required this.songs,
    this.isUserPlaylist = false,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    List<Song> songsList = [];
    if (json['songs'] != null) {
      songsList = (json['songs'] as List)
          .map((songJson) => Song.fromJson(songJson))
          .toList();
    }

    return Playlist(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      coverUrl: json['cover_url'],
      createdBy: json['created_by'],
      songs: songsList,
      isUserPlaylist: json['is_user_playlist'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cover_url': coverUrl,
      'created_by': createdBy,
      'songs': songs.map((song) => song.toJson()).toList(),
      'is_user_playlist': isUserPlaylist,
    };
  }
}
