import 'package:flutter/material.dart';
import 'dart:async';
import 'package:just_audio/just_audio.dart' as audio;
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../main.dart' as app;

class PlayerScreen extends StatefulWidget {
  final Song song;
  final List<Song> playlist;
  final int currentIndex;

  const PlayerScreen({
    super.key,
    required this.song,
    this.playlist = const [],
    this.currentIndex = 0,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin {
  bool isPlaying = false;
  bool isShuffle = false;
  bool isRepeat = false;
  bool isFavorite = false;
  double currentPosition = 0.0;
  double maxDuration = 100.0;
  Timer? _simulationTimer;
  late AnimationController _playPauseController;

  // Reference to the PlayerState provider
  late app.PlayerState _playerStateProvider;

  // Current song and playlist
  late Song _currentSong;
  late List<Song> _playlist;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentSong = widget.song;
    _playlist = widget.playlist.isEmpty ? [widget.song] : widget.playlist;
    _currentIndex = widget.currentIndex;

    // Get the player state provider
    _playerStateProvider = Provider.of<app.PlayerState>(context, listen: false);

    // Check if the song is a favorite
    isFavorite = _playerStateProvider.isFavorite(_currentSong.id);

    // Set the initial playing state based on the provider
    isPlaying = _playerStateProvider.isPlaying;

    // Set the max duration
    maxDuration = _currentSong.duration.inSeconds.toDouble();

    // Initialize the animation controller
    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Set the animation state based on the current playing state
    if (isPlaying) {
      _playPauseController.forward();
    } else {
      _playPauseController.reverse();
    }

    // Play the song using the centralized audio player
    _playerStateProvider.playSong(
      _currentSong,
      playlist: _playlist,
      index: _currentIndex,
    );

    // Listen for position updates from the provider
    _setupPositionListener();
  }

  void _setupPositionListener() {
    // Update the UI when the position changes
    _playerStateProvider.addListener(() {
      if (mounted) {
        setState(() {
          currentPosition = _playerStateProvider.currentPosition;
          isPlaying = _playerStateProvider.isPlaying;

          // Update animation controller
          if (isPlaying) {
            _playPauseController.forward();
          } else {
            _playPauseController.reverse();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    // Cancel the simulation timer if it exists
    _simulationTimer?.cancel();

    // Dispose the animation controller
    _playPauseController.dispose();

    super.dispose();
  }

  void _playAudio() {
    _playerStateProvider.setPlaying(true);
    setState(() {
      isPlaying = true;
    });
    _playPauseController.forward();
  }

  void _pauseAudio() {
    _playerStateProvider.setPlaying(false);
    setState(() {
      isPlaying = false;
    });
    _playPauseController.reverse();
  }

  void _seekAudio(double position) {
    _playerStateProvider.seekTo(position);
    setState(() {
      currentPosition = position;
    });
  }

  void _playNextSong() {
    if (_playlist.length <= 1) return;

    _playerStateProvider.playNext();

    setState(() {
      _currentIndex = _playerStateProvider.currentIndex;
      _currentSong = _playerStateProvider.currentSong!;
      isFavorite = _playerStateProvider.isFavorite(_currentSong.id);
      maxDuration = _currentSong.duration.inSeconds.toDouble();
      currentPosition = 0.0;
    });
  }

  void _playPreviousSong() {
    if (_playlist.length <= 1) return;

    _playerStateProvider.playPrevious();

    setState(() {
      _currentIndex = _playerStateProvider.currentIndex;
      _currentSong = _playerStateProvider.currentSong!;
      isFavorite = _playerStateProvider.isFavorite(_currentSong.id);
      maxDuration = _currentSong.duration.inSeconds.toDouble();
      currentPosition = 0.0;
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            _buildAppBar(),

            // Album Cover
            Expanded(child: _buildAlbumCover()),

            // Simulation Notice
            _buildSimulationNotice(),

            // Song Info and Controls
            _buildSongInfo(),
            _buildProgressBar(),
            _buildPlaybackControls(),
            _buildAdditionalControls(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSimulationNotice() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.blue, width: 1.0),
      ),
      child: const Row(
        children: [
          Icon(Icons.music_note, color: Colors.blue),
          SizedBox(width: 8.0),
          Expanded(
            child: Text(
              "Playing audio from remote URLs. Adjust your volume to hear the music.",
              style: TextStyle(color: Colors.blue, fontSize: 12.0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down),
            onPressed: () {
              // Update the current song and playback state in the provider
              _playerStateProvider.playSong(
                _currentSong,
                playlist: _playlist,
                index: _currentIndex,
              );

              // Set the playing state to match current state
              if (isPlaying) {
                _playerStateProvider.setPlaying(true);
              } else {
                _playerStateProvider.setPlaying(false);
              }

              // Update current position if needed
              _playerStateProvider.seekTo(currentPosition);

              // Show the mini player
              _playerStateProvider.showPlayer();

              // Navigate back
              Navigator.pop(context);
            },
          ),
          Column(
            children: [
              const Text(
                'PLAYING FROM PLAYLIST',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.normal,
                  color: AppTheme.textColorSecondary,
                ),
              ),
              Text(
                _currentSong.albumName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _buildAlbumCover() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            widget.song.coverUrl,
            width: 300,
            height: 300,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              // Fallback if image fails to load
              return Container(
                width: 300,
                height: 300,
                color: Colors.deepPurple[800],
                child: const Center(
                  child: Icon(Icons.music_note, size: 100, color: Colors.white),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSongInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentSong.title,
                  style: AppTheme.headlineSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _currentSong.artistName,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textColorSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppTheme.primaryColor : AppTheme.textColor,
            ),
            onPressed: () {
              // Toggle favorite status
              _playerStateProvider.toggleFavorite(_currentSong);

              // Update local state
              setState(() {
                isFavorite = !isFavorite;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: AppTheme.primaryColor,
              inactiveTrackColor: AppTheme.dividerColor,
              thumbColor: AppTheme.primaryColor,
              overlayColor: AppTheme.primaryColor.withOpacity(0.2),
            ),
            child: Slider(
              min: 0.0,
              max: maxDuration,
              value: currentPosition.clamp(0.0, maxDuration),
              onChanged: (value) {
                setState(() {
                  currentPosition = value;
                });
              },
              onChangeEnd: (value) {
                _seekAudio(value);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(Duration(seconds: currentPosition.toInt())),
                  style: AppTheme.bodySmall,
                ),
                Text(
                  _formatDuration(Duration(seconds: maxDuration.toInt())),
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(
              Icons.shuffle,
              color: isShuffle
                  ? AppTheme.primaryColor
                  : AppTheme.textColorSecondary,
              size: 24,
            ),
            onPressed: () {
              setState(() {
                isShuffle = !isShuffle;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.skip_previous, size: 40),
            onPressed: _playPreviousSong,
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor,
            ),
            child: IconButton(
              icon: Icon(
                isPlaying ? Icons.pause : Icons.play_arrow,
                size: 32,
                color: Colors.white,
              ),
              onPressed: () {
                if (isPlaying) {
                  _pauseAudio();
                } else {
                  _playAudio();
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.skip_next, size: 40),
            onPressed: _playNextSong,
          ),
          IconButton(
            icon: Icon(
              isRepeat ? Icons.repeat_one : Icons.repeat,
              color: isRepeat
                  ? AppTheme.primaryColor
                  : AppTheme.textColorSecondary,
              size: 24,
            ),
            onPressed: () {
              setState(() {
                isRepeat = !isRepeat;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.devices, size: 24),
            onPressed: () {},
          ),
          IconButton(icon: const Icon(Icons.share, size: 24), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.playlist_play, size: 24),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
