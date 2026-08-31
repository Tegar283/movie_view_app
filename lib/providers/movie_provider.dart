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

  bool _isLoadingMoreNowPlaying = false;
  bool get isLoadingMoreNowPlaying => _isLoadingMoreNowPlaying;

  String? error;

  int _popularPage = 1;
  bool hasMorePopular = true;

  int _nowPlayingPage = 1;
  bool hasMoreNowPlaying = true;

  int _topRatedPage = 1;
  bool hasMoreTopRated = true;

  bool _isLoadingMoreTopRated = false;

  bool get isLoadingMoreTopRated => _isLoadingMoreTopRated;

  int _upcomingPage = 2;
  bool hasMoreUpcoming = true;

  bool _isLoadingMoreUpcoming = false;

  bool get isLoadingMoreUpcoming => _isLoadingMoreUpcoming;

  Future<void> loadMovies() async {
    isLoading = true;
    error = null;

    nowPlaying = [];
    popular = [];
    topRated = [];
    upcoming = [];

    _popularPage = 1;
    hasMorePopular = true;

    _nowPlayingPage = 1;
    hasMoreNowPlaying = true;

    _topRatedPage = 1;
    hasMoreTopRated = true;

    _upcomingPage = 2;
    hasMoreUpcoming = true;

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

  Future<void> loadMoreNowPlaying() async {
    if (_isLoadingMoreNowPlaying || !hasMoreNowPlaying) {
      return;
    }

    _isLoadingMoreNowPlaying = true;
    notifyListeners();

    final nextPage = _nowPlayingPage + 1;

    try {
      final newMovies = await _apiService.getMovies(
        '/movie/now_playing',
        page: nextPage,
      );

      if (newMovies.isEmpty) {
        hasMoreNowPlaying = false;
      } else {
        nowPlaying.addAll(newMovies);
        _nowPlayingPage = nextPage;

        if (newMovies.length < 20) {
          hasMoreNowPlaying = false;
        }
      }
    } catch (e) {
      // Gagal memuat halaman berikutnya
    } finally {
      _isLoadingMoreNowPlaying = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreTopRated() async {
    if (_isLoadingMoreTopRated || !hasMoreTopRated) {
      return;
    }

    _isLoadingMoreTopRated = true;
    notifyListeners();

    final nextPage = _topRatedPage + 1;

    try {
      final newMovies = await _apiService.getMovies(
        '/movie/top_rated',
        page: nextPage,
      );

      if (newMovies.isEmpty) {
        hasMoreTopRated = false;
      } else {
        topRated.addAll(newMovies);
        _topRatedPage = nextPage;

        if (newMovies.length < 20) {
          hasMoreTopRated = false;
        }
      }
    } finally {
      _isLoadingMoreTopRated = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreUpcoming() async {
    if (_isLoadingMoreUpcoming || !hasMoreUpcoming) {
      return;
    }

    _isLoadingMoreUpcoming = true;
    notifyListeners();

    final nextPage = _upcomingPage + 1;

    try {
      final newMovies = await _apiService.getUpcomingMovies(page: nextPage);

      if (newMovies.isEmpty) {
        hasMoreUpcoming = false;
      } else {
        final existingIds = upcoming.map((m) => m.id).toSet();

        final uniqueMovies = newMovies
            .where((m) => existingIds.add(m.id))
            .toList();

        upcoming.addAll(uniqueMovies);
        _upcomingPage = nextPage;

        if (newMovies.length < 20) {
          hasMoreUpcoming = false;
        }
      }
    } finally {
      _isLoadingMoreUpcoming = false;
      notifyListeners();
    }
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
    } finally {
      _isLoadingMorePopular = false;
      notifyListeners();
    }
  }
}
