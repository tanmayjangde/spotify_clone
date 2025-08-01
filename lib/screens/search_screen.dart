import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../utils/theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Artist> artists = [];
  List<Song> songs = [];
  List<Song> searchResults = [];
  bool isLoading = true;
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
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

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        isSearching = false;
        searchResults = [];
      });
      return;
    }

    final results = songs.where((song) {
      return song.title.toLowerCase().contains(query.toLowerCase()) ||
          song.artistName.toLowerCase().contains(query.toLowerCase());
    }).toList();

    setState(() {
      isSearching = true;
      searchResults = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _performSearch,
                    decoration: InputDecoration(
                      hintText: 'Artists, songs, or podcasts',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppTheme.surfaceColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: isSearching
                      ? _buildSearchResults()
                      : _buildBrowseCategories(),
                ),
              ],
            ),
    );
  }

  Widget _buildSearchResults() {
    if (searchResults.isEmpty) {
      return const Center(child: Text('No results found'));
    }

    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final song = searchResults[index];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: 50,
              height: 50,
              color: Colors.blue[800],
              child: const Icon(
                Icons.music_note,
                size: 25,
                color: Colors.white,
              ),
            ),
          ),
          title: Text(song.title),
          subtitle: Text(song.artistName),
          onTap: () {
            // Navigate to player screen with the selected song
          },
        );
      },
    );
  }

  Widget _buildBrowseCategories() {
    // Define some browse categories
    final List<Map<String, dynamic>> categories = [
      {'name': 'Pop', 'color': Colors.pink},
      {'name': 'Rock', 'color': Colors.red},
      {'name': 'Hip-Hop', 'color': Colors.orange},
      {'name': 'Electronic', 'color': Colors.purple},
      {'name': 'R&B', 'color': Colors.blue},
      {'name': 'Jazz', 'color': Colors.teal},
      {'name': 'Classical', 'color': Colors.indigo},
      {'name': 'Country', 'color': Colors.brown},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your top genres', style: AppTheme.headlineSmall),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Container(
                decoration: BoxDecoration(
                  color: category['color'],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(category['name'], style: AppTheme.titleLarge),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const Text('Popular Artists', style: AppTheme.headlineSmall),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: artists.length,
              itemBuilder: (context, index) {
                final artist = artists[index];
                return Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 16),
                  child: Column(
                    children: [
                      ClipOval(
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.orange[800],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          ),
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
              },
            ),
          ),
        ],
      ),
    );
  }
}
