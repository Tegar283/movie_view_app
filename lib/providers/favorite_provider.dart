import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';

class FavoriteProvider extends ChangeNotifier {
  List<Movie> favorites = [];
  bool isLoading = true;

  Future<void> loadFavorites() async {
    isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1200));

    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('favorites') ?? [];

    favorites = data.map((item) => Movie.fromJson(jsonDecode(item))).toList();

    isLoading = false;
    notifyListeners();
  }

  bool isFavorite(int id) {
    return favorites.any((movie) => movie.id == id);
  }

  Future<void> toggleFavorite(Movie movie) async {
    final prefs = await SharedPreferences.getInstance();

    if (isFavorite(movie.id)) {
      favorites.removeWhere((item) => item.id == movie.id);
    } else {
      favorites.add(movie);
    }

    await _saveFavorites(prefs);

    notifyListeners();
  }

  Future<void> deleteFavorites(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();

    favorites.removeWhere((movie) => ids.contains(movie.id));

    await _saveFavorites(prefs);

    notifyListeners();
  }

  Future<void> _saveFavorites(SharedPreferences prefs) async {
    await prefs.setStringList(
      'favorites',
      favorites.map((movie) => jsonEncode(movie.toJson())).toList(),
    );
  }
}
