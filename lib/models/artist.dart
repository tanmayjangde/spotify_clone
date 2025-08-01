import 'album.dart';

class Artist {
  final String id;
  final String name;
  final String imageUrl;
  final String bio;
  final List<Album> albums;
  final bool isFollowed;

  Artist({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.bio,
    required this.albums,
    this.isFollowed = false,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    List<Album> albumsList = [];
    if (json['albums'] != null) {
      albumsList = (json['albums'] as List)
          .map((albumJson) => Album.fromJson(albumJson))
          .toList();
    }

    return Artist(
      id: json['id'],
      name: json['name'],
      imageUrl: json['image_url'],
      bio: json['bio'],
      albums: albumsList,
      isFollowed: json['is_followed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'bio': bio,
      'albums': albums.map((album) => album.toJson()).toList(),
      'is_followed': isFollowed,
    };
  }
}
