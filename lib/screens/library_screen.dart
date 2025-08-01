import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../main.dart';
import 'favorites_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Playlist> playlists = [];
  List<Artist> artists = [];
  List<Album> albums = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      // Load playlists
      final String playlistsJson = await rootBundle.loadString(
        'assets/data/playlists.json',
      );
      final List<dynamic> playlistsData = json.decode(playlistsJson);
      final loadedPlaylists = playlistsData
          .map((data) => Playlist.fromJson(data))
          .toList();

      // Load artists
      final String artistsJson = await rootBundle.loadString(
        'assets/data/artists.json',
      );
      final List<dynamic> artistsData = json.decode(artistsJson);
      final loadedArtists = artistsData
          .map((data) => Artist.fromJson(data))
          .toList();

      // Load albums
      final String albumsJson = await rootBundle.loadString(
        'assets/data/albums.json',
      );
      final List<dynamic> albumsData = json.decode(albumsJson);
      final loadedAlbums = albumsData
          .map((data) => Album.fromJson(data))
          .toList();

      setState(() {
        playlists = loadedPlaylists;
        artists = loadedArtists;
        albums = loadedAlbums;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint('Error loading data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Library'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.add), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Playlists'),
            Tab(text: 'Artists'),
            Tab(text: 'Albums'),
            Tab(text: 'Favorites'),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildPlaylistsTab(),
                _buildArtistsTab(),
                _buildAlbumsTab(),
                _buildFavoritesTab(),
              ],
            ),
    );
  }

  Widget _buildPlaylistsTab() {
    return ListView.builder(
      itemCount: playlists.length,
      itemBuilder: (context, index) {
        final playlist = playlists[index];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: 50,
              height: 50,
              color: Colors.green[800],
              child: const Icon(
                Icons.playlist_play,
                size: 25,
                color: Colors.white,
              ),
            ),
          ),
          title: Text(playlist.name),
          subtitle: Text('Playlist • ${playlist.createdBy}'),
          onTap: () {
            // Navigate to playlist details
          },
        );
      },
    );
  }

  Widget _buildArtistsTab() {
    return ListView.builder(
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        return ListTile(
          leading: ClipOval(
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.orange[800],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, size: 25, color: Colors.white),
            ),
          ),
          title: Text(artist.name),
          subtitle: const Text('Artist'),
          onTap: () {
            // Navigate to artist details
          },
        );
      },
    );
  }

  Widget _buildAlbumsTab() {
    return ListView.builder(
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: 50,
              height: 50,
              color: Colors.red[800],
              child: const Icon(Icons.album, size: 25, color: Colors.white),
            ),
          ),
          title: Text(album.title),
          subtitle: Text('Album • ${album.artistName}'),
          onTap: () {
            // Navigate to album details
          },
        );
      },
    );
  }

  Widget _buildFavoritesTab() {
    return Consumer<PlayerState>(
      builder: (context, playerState, child) {
        return Column(
          children: [
            ListTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.purple[800],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              title: const Text('Favorite Songs'),
              subtitle: Text('${playerState.favorites.length} songs'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoritesScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 48,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tap the heart icon on a song to add it to your favorites',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FavoritesScreen(),
                          ),
                        );
                      },
                      child: const Text('View Favorite Songs'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
