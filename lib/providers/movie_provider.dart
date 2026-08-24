import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api.dart';

class MovieProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Movie> nowPlaying = [];
  List<Movie> popular = [];
  List<Movie> topRated = [];

  bool isLoading = false;
  String? error;

  Future<void> loadMovies() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.getMovies('/movie/now_playing'),
        _apiService.getMovies('/movie/popular'),
        _apiService.getMovies('/movie/top_rated'),
      ]);

      nowPlaying = results[0];
      popular = results[1];
      topRated = results[2];
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }
}
