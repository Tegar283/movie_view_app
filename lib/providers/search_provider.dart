import 'dart:async';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api.dart'; // Pastikan nama file service kamu sesuai (api.dart atau api_service.dart)

class SearchProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Movie> results = [];
  bool loading = false;
  String? error;

  Timer? _timer;

  // 1. Pencarian berdasarkan teks/judul
  void search(String query) {
    _timer?.cancel();

    if (query.trim().isEmpty) {
      results = [];
      error = null;
      notifyListeners();
      return;
    }

    _timer = Timer(
      const Duration(milliseconds: 500),
      () => _search(query.trim()),
    );
  }

  // 2. Pencarian berdasarkan Genre ID (Sudah diperbaiki nama variabelnya)
  Future<void> searchByGenre(int genreId) async {
    _timer?.cancel(); // Batalkan timer pencarian teks jika sedang berjalan

    loading = true;
    error = null;
    notifyListeners();

    try {
      final movies = await api.getMoviesByGenre(genreId);
      results = movies.where((movie) => movie.posterPath.isNotEmpty).toList();
    } catch (e) {
      results = [];
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _search(String query) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final movies = await api.searchMovies(query);
      results = movies.where((movie) => movie.posterPath.isNotEmpty).toList();
    } catch (e) {
      results = [];
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
