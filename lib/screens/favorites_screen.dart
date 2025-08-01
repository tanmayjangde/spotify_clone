import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../main.dart';
import 'player_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Songs'),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: Consumer<PlayerState>(
        builder: (context, playerState, child) {
          // Get all songs from the provider
          final allSongs = playerState.playlist;

          // Filter favorite songs
          final favoriteSongs = allSongs
              .where((song) => playerState.isFavorite(song.id))
              .toList();

          if (favoriteSongs.isEmpty) {
            return const Center(
              child: Text(
                'No favorite songs yet',
                style: TextStyle(color: AppTheme.textColorSecondary),
              ),
            );
          }

          return ListView.builder(
            itemCount: favoriteSongs.length,
            itemBuilder: (context, index) {
              final song = favoriteSongs[index];
              return ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    image: DecorationImage(
                      image: AssetImage(song.coverUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                title: Text(
                  song.title,
                  style: AppTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  song.artistName,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textColorSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: AppTheme.primaryColor,
                      ),
                      onPressed: () {
                        playerState.toggleFavorite(song);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () {
                        // Play the song
                        playerState.playSong(
                          song,
                          playlist: favoriteSongs,
                          index: index,
                        );

                        // Navigate to player screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlayerScreen(
                              song: song,
                              playlist: favoriteSongs,
                              currentIndex: index,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                onTap: () {
                  // Play the song
                  playerState.playSong(
                    song,
                    playlist: favoriteSongs,
                    index: index,
                  );

                  // Navigate to player screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlayerScreen(
                        song: song,
                        playlist: favoriteSongs,
                        currentIndex: index,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
