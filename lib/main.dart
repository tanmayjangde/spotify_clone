import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart' as audio;
import 'dart:async';
import 'utils/theme.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/library_screen.dart';
import 'screens/player_screen.dart';
import 'widgets/mini_player.dart';
import 'models/models.dart';
import 'services/favorites_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Set preferred orientations to portrait only
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(
    ChangeNotifierProvider(
      create: (context) => PlayerState(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spotify Clone',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themeData(),
      home: const MainScreen(),
    );
  }
}

// Player state management
class PlayerState extends ChangeNotifier {
  // Song and playlist information
  Song? _currentSong;
  List<Song> _playlist = [];
  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _showMiniPlayer = false;
  double _currentPosition = 0.0;

  // Favorites
  Set<String> _favorites = {};
  final FavoritesService _favoritesService = FavoritesService();

  // Centralized audio player
  late audio.AudioPlayer _audioPlayer;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<audio.PlayerState>? _playerStateSubscription;

  // Sample URLs for demonstration
  final Map<String, String> _sampleUrls = {
    'Shape of You':
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    'Blinding Lights':
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    'Bad Guy': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    'Uptown Funk':
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    'Watermelon Sugar':
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
    'Don\'t Start Now':
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3',
    'Levitating':
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3',
    'Circles': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
  };

  Song? get currentSong => _currentSong;
  List<Song> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get showMiniPlayer => _showMiniPlayer;
  Set<String> get favorites => _favorites;
  double get currentPosition => _currentPosition;

  PlayerState() {
    _initAudioPlayer();
    _loadFavorites();
  }

  void _initAudioPlayer() {
    _audioPlayer = audio.AudioPlayer();

    // Set up position stream listener
    _positionSubscription = _audioPlayer.positionStream.listen((position) {
      _currentPosition = position.inSeconds.toDouble();
      notifyListeners();
    });

    // Set up player state stream listener
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((
      audio.PlayerState state,
    ) {
      _isPlaying = state.playing;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    _favorites = await _favoritesService.getFavorites();
    notifyListeners();
  }

  Future<void> _loadAndPlaySong(Song song) async {
    if (song.title.isEmpty) return;

    try {
      // Get a URL based on the song title, or use a default if not found
      final url =
          _sampleUrls[song.title] ??
          'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

      // Load the audio from the URL
      await _audioPlayer.setUrl(url);

      // Play the audio if isPlaying is true
      if (_isPlaying) {
        _audioPlayer.play();
      }
    } catch (e) {
      print('Error loading audio: $e');
    }
  }

  Future<void> playSong(
    Song song, {
    List<Song> playlist = const [],
    int index = 0,
  }) async {
    _currentSong = song;
    _playlist = playlist.isEmpty ? [song] : playlist;
    _currentIndex = index;
    _isPlaying = true;
    _showMiniPlayer = true;

    // Load and play the song
    await _loadAndPlaySong(song);

    notifyListeners();
  }

  void togglePlayPause() {
    if (_currentSong != null) {
      _isPlaying = !_isPlaying;

      if (_isPlaying) {
        _audioPlayer.play();
      } else {
        _audioPlayer.pause();
      }

      notifyListeners();
    }
  }

  void setPlaying(bool playing) {
    if (_currentSong != null) {
      _isPlaying = playing;

      if (_isPlaying) {
        _audioPlayer.play();
      } else {
        _audioPlayer.pause();
      }

      notifyListeners();
    }
  }

  void seekTo(double position) {
    if (_currentSong != null) {
      _audioPlayer.seek(Duration(seconds: position.toInt()));
      _currentPosition = position;
      notifyListeners();
    }
  }

  Future<void> playNext() async {
    if (_playlist.isEmpty || _playlist.length <= 1) return;

    _currentIndex = (_currentIndex + 1) % _playlist.length;
    _currentSong = _playlist[_currentIndex];
    _isPlaying = true;

    // Load and play the next song
    await _loadAndPlaySong(_currentSong!);

    notifyListeners();
  }

  Future<void> playPrevious() async {
    if (_playlist.isEmpty || _playlist.length <= 1) return;

    _currentIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    _currentSong = _playlist[_currentIndex];
    _isPlaying = true;

    // Load and play the previous song
    await _loadAndPlaySong(_currentSong!);

    notifyListeners();
  }

  void showPlayer() {
    _showMiniPlayer = true;
    notifyListeners();
  }

  void hidePlayer() {
    _showMiniPlayer = false;
    notifyListeners();
  }

  // Favorites management
  bool isFavorite(String songId) {
    return _favorites.contains(songId);
  }

  Future<void> toggleFavorite(Song song) async {
    if (_favorites.contains(song.id)) {
      _favorites.remove(song.id);
    } else {
      _favorites.add(song.id);
    }

    // Update the current song if it's the one being toggled
    if (_currentSong != null && _currentSong!.id == song.id) {
      // Create a new Song with updated isFavorite status
      _currentSong = Song(
        id: song.id,
        title: song.title,
        artistId: song.artistId,
        artistName: song.artistName,
        albumId: song.albumId,
        albumName: song.albumName,
        coverUrl: song.coverUrl,
        songUrl: song.songUrl,
        duration: song.duration,
        isFavorite: !song.isFavorite,
      );
    }

    // Persist the change
    await _favoritesService.toggleFavorite(song.id);

    notifyListeners();
  }

  Future<List<Song>> getFavoriteSongs(List<Song> allSongs) async {
    return allSongs.where((song) => _favorites.contains(song.id)).toList();
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  // Screens to be displayed in the bottom navigation bar
  final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(),
    const LibraryScreen(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final playerState = Provider.of<PlayerState>(context);

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mini player
          if (playerState.showMiniPlayer && playerState.currentSong != null)
            MiniPlayer(
              song: playerState.currentSong!,
              playlist: playerState.playlist,
              currentIndex: playerState.currentIndex,
              isPlaying: playerState.isPlaying,
              onPlay: () {
                // Start playing the audio
                playerState.setPlaying(true);
              },
              onPause: () {
                // Pause the audio
                playerState.setPlaying(false);
              },
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PlayerScreen(
                      song: playerState.currentSong!,
                      playlist: playerState.playlist,
                      currentIndex: playerState.currentIndex,
                    ),
                  ),
                );
              },
            ),

          // Bottom navigation bar
          BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Search',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.library_music),
                label: 'Your Library',
              ),
            ],
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
          ),
        ],
      ),
    );
  }
}
