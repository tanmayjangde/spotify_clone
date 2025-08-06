import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import 'player_screen.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Playlist> playlists = [];
  List<Album> albums = [];
  List<Artist> artists = [];
  List<Song> songs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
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

      // Load albums
      final String albumsJson = await rootBundle.loadString(
        'assets/data/albums.json',
      );
      final List<dynamic> albumsData = json.decode(albumsJson);
      final loadedAlbums = albumsData
          .map((data) => Album.fromJson(data))
          .toList();

      // Load artists
      final String artistsJson = await rootBundle.loadString(
        'assets/data/artists.json',
      );
      final List<dynamic> artistsData = json.decode(artistsJson);
      final loadedArtists = artistsData
          .map((data) => Artist.fromJson(data))
          .toList();

      // Load songs
      final String songsJson = await rootBundle.loadString(
        'assets/data/songs.json',
      );
      final List<dynamic> songsData = json.decode(songsJson);
      final loadedSongs = songsData.map((data) => Song.fromJson(data)).toList();

      setState(() {
        playlists = loadedPlaylists;
        albums = loadedAlbums;
        artists = loadedArtists;
        songs = loadedSongs;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint('Error loading data: $e');
    }
  }

  void _navigateToPlayerScreen(
    Song song, {
    List<Song> playlist = const [],
    int index = 0,
  }) {
    // If no playlist is provided, use the song as a single-item playlist
    final songPlaylist = playlist.isEmpty ? [song] : playlist;
    final songIndex = playlist.isEmpty ? 0 : index;

    // Update the player state
    final playerState = Provider.of<PlayerState>(context, listen: false);
    playerState.playSong(song, playlist: songPlaylist, index: songIndex);

    // Navigate to the player screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlayerScreen(
          song: song,
          playlist: songPlaylist,
          currentIndex: songIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: AppTheme.backgroundColor,
                  floating: true,
                  title: const Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.grey,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Home',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.history),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () {},
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Featured Item
                        _buildFeaturedItem(),
                        const SizedBox(height: 24),

                        // Popular Radio
                        _buildSection(
                          title: 'Popular radio',
                          items: playlists.take(3).toList(),
                          itemBuilder: (item) => _buildRadioItem(item),
                        ),
                        const SizedBox(height: 24),

                        // Your Recent Rotation
                        _buildSection(
                          title: 'Your recent rotation',
                          items: songs.take(5).toList(),
                          itemBuilder: (item) => _buildSongItem(item),
                        ),
                        const SizedBox(height: 24),

                        // Popular Artists
                        _buildSection(
                          title: 'Popular artists',
                          items: artists,
                          itemBuilder: (item) => _buildArtistItem(item),
                        ),
                        const SizedBox(height: 24),

                        // Quiet Time
                        _buildMoodSection(),
                        const SizedBox(height: 24),

                        // Popular Albums and Singles
                        _buildSection(
                          title: 'Popular albums and singles',
                          items: albums,
                          itemBuilder: (item) => _buildAlbumItem(item),
                        ),
                        const SizedBox(height: 24),

                        // Charts
                        _buildChartsSection(),
                        const SizedBox(height: 24),

                        // New Releases
                        _buildSection(
                          title: 'New releases for you',
                          items: albums.take(3).toList(),
                          itemBuilder: (item) => _buildAlbumItem(item),
                        ),
                        const SizedBox(height: 24),

                        // Sleep
                        _buildSleepSection(),
                        const SizedBox(height: 24),

                        // Find Your Next Favorite Song
                        _buildFindNextSongSection(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFeaturedItem() {
    final featuredSong = songs.isNotEmpty ? songs.first : null;
    if (featuredSong == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => _navigateToPlayerScreen(featuredSong),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
              child: Image.asset(
                featuredSong.coverUrl,
                width: 200,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback if image fails to load
                  return Container(
                    width: 200,
                    height: 200,
                    color: Colors.purple[800],
                    child: const Center(
                      child: Icon(Icons.album, size: 80, color: Colors.white),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      featuredSong.title,
                      style: AppTheme.headlineSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      featuredSong.artistName,
                      style: AppTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 20,
                          child: IconButton(
                            icon: const Icon(
                              Icons.play_arrow,
                              color: Colors.black,
                            ),
                            onPressed: () => _navigateToPlayerScreen(
                              featuredSong,
                              playlist: songs,
                              index: songs.indexOf(featuredSong),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection<T>({
    required String title,
    required List<T> items,
    required Widget Function(T) itemBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTheme.headlineSmall),
            TextButton(onPressed: () {}, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              return itemBuilder(items[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRadioItem(Playlist playlist) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              playlist.coverUrl,
              width: 140,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if image fails to load
                return Container(
                  width: 140,
                  height: 120,
                  color: Colors.green[800],
                  child: const Center(
                    child: Icon(
                      Icons.playlist_play,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            playlist.name,
            style: AppTheme.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'Created by ${playlist.createdBy}',
            style: AppTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSongItem(Song song) {
    return GestureDetector(
      onTap: () => _navigateToPlayerScreen(
        song,
        playlist: songs,
        index: songs.indexOf(song),
      ),
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    song.coverUrl,
                    width: 140,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback if image fails to load
                      return Container(
                        width: 140,
                        height: 120,
                        color: Colors.blue[800],
                        child: const Center(
                          child: Icon(
                            Icons.music_note,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: AppTheme.primaryColor,
                    radius: 16,
                    child: IconButton(
                      icon: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 16,
                      ),
                      onPressed: () => _navigateToPlayerScreen(
                        song,
                        playlist: songs,
                        index: songs.indexOf(song),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              song.title,
              style: AppTheme.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              song.artistName,
              style: AppTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtistItem(Artist artist) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          ClipOval(
            child: Image.asset(
              artist.imageUrl,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if image fails to load
                return Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.orange[800],
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            artist.name,
            style: AppTheme.bodyMedium,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumItem(Album album) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              album.coverUrl,
              width: 140,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if image fails to load
                return Container(
                  width: 140,
                  height: 120,
                  color: Colors.red[800],
                  child: const Center(
                    child: Icon(Icons.album, size: 60, color: Colors.white),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            album.title,
            style: AppTheme.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            album.artistName,
            style: AppTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMoodSection() {
    final moods = [
      {'name': 'Sleep', 'color': Colors.indigo.shade900},
      {'name': 'Soft 90s', 'color': Colors.purple.shade900},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quiet time...', style: AppTheme.headlineSmall),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: moods.length,
            itemBuilder: (context, index) {
              final mood = moods[index];
              return Container(
                width: 180,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: mood['color'] as Color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    mood['name'] as String,
                    style: AppTheme.titleMedium,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChartsSection() {
    final charts = [
      {'name': 'Top 50', 'color': Colors.blue.shade900},
      {'name': 'Hot Hits', 'color': Colors.red.shade900},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Charts', style: AppTheme.headlineSmall),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: charts.length,
            itemBuilder: (context, index) {
              final chart = charts[index];
              return Container(
                width: 140,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: chart['color'] as Color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    chart['name'] as String,
                    style: AppTheme.titleMedium,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSleepSection() {
    return Container(
      width: double.infinity,
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo.shade900,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 88,
              height: 88,
              color: Colors.indigo[900],
              child: const Center(
                child: Icon(Icons.nightlight, size: 40, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sleep',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Gentle ambient tracks to help you sleep',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFindNextSongSection() {
    final categories = [
      {'name': 'Made for You', 'color': Colors.purple.shade900},
      {'name': 'New Releases', 'color': Colors.green.shade900},
      {'name': 'Similar to', 'color': Colors.orange.shade900},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Find your next favorite song',
          style: AppTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: category['color'] as Color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    category['name'] as String,
                    style: AppTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
