import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../screens/player_screen.dart';
import '../utils/theme.dart';
import '../main.dart';

class MiniPlayer extends StatelessWidget {
  final Song song;
  final List<Song> playlist;
  final int currentIndex;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onTap;

  const MiniPlayer({
    super.key,
    required this.song,
    required this.playlist,
    required this.currentIndex,
    required this.isPlaying,
    required this.onPlay,
    required this.onPause,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Album cover
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(song.coverUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Song info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      song.title,
                      style: AppTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      song.artistName,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textColorSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

            // Favorite button
            Consumer<PlayerState>(
              builder: (context, playerState, child) {
                final isFavorite = playerState.isFavorite(song.id);
                return IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? AppTheme.primaryColor
                        : AppTheme.textColorSecondary,
                    size: 20,
                  ),
                  onPressed: () {
                    playerState.toggleFavorite(song);
                  },
                );
              },
            ),

            // Play/pause button
            Consumer<PlayerState>(
              builder: (context, playerState, child) {
                // Use the state from the provider
                final isCurrentlyPlaying = playerState.isPlaying;
                return IconButton(
                  icon: Icon(
                    isCurrentlyPlaying ? Icons.pause : Icons.play_arrow,
                    color: AppTheme.primaryColor,
                  ),
                  onPressed: isCurrentlyPlaying ? onPause : onPlay,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
