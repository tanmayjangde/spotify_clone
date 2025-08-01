import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorites';

  // Get all favorite song IDs
  Future<Set<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    return favorites.toSet();
  }

  // Add a song to favorites
  Future<bool> addFavorite(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    if (!favorites.contains(songId)) {
      favorites.add(songId);
      return await prefs.setStringList(_favoritesKey, favorites);
    }

    return true;
  }

  // Remove a song from favorites
  Future<bool> removeFavorite(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    if (favorites.contains(songId)) {
      favorites.remove(songId);
      return await prefs.setStringList(_favoritesKey, favorites);
    }

    return true;
  }

  // Toggle favorite status
  Future<bool> toggleFavorite(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    if (favorites.contains(songId)) {
      favorites.remove(songId);
    } else {
      favorites.add(songId);
    }

    return await prefs.setStringList(_favoritesKey, favorites);
  }

  // Check if a song is a favorite
  Future<bool> isFavorite(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    return favorites.contains(songId);
  }

  // Get all favorite songs
  Future<List<Song>> getFavoriteSongs(List<Song> allSongs) async {
    final favoriteIds = await getFavorites();
    return allSongs.where((song) => favoriteIds.contains(song.id)).toList();
  }
}
