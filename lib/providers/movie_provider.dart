import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api.dart';

class MovieProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Movie> nowPlaying = [];
  List<Movie> popular = [];
  List<Movie> topRated = [];
  List<Movie> upcoming = [];

  bool isLoading = false;
  bool _isLoadingMorePopular = false;
  bool get isLoadingMorePopular => _isLoadingMorePopular;
  String? error;

  int _popularPage = 1;
  bool hasMorePopular = true;

  Future<void> loadMovies() async {
    isLoading = true;
    error = null;

    nowPlaying = [];
    popular = [];
    topRated = [];
    upcoming = [];

    _popularPage = 1;
    hasMorePopular = true;

    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.getMovies('/movie/now_playing', page: 1),
        _apiService.getMovies('/movie/popular', page: 1),
        _apiService.getMovies('/movie/top_rated', page: 1),
        _apiService.getUpcomingMovies(page: 1),
        _apiService.getUpcomingMovies(page: 2),
      ]);

      nowPlaying = results[0];
      popular = results[1];
      topRated = results[2];

      final combinedUpcoming = [...results[3], ...results[4]];
      final ids = <int>{};
      upcoming = combinedUpcoming.where((m) => ids.add(m.id)).toList();
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadMorePopular() async {
    if (_isLoadingMorePopular) return;

    _isLoadingMorePopular = true;
    notifyListeners();

    _popularPage++;
    try {
      final newMovies = await _apiService.getMovies(
        '/movie/popular',
        page: _popularPage,
      );
      popular.addAll(newMovies);
    } catch (e) {
    } finally {
      _isLoadingMorePopular = false;
      notifyListeners();
    }
  }
}
