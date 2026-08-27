import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie.dart';

class ApiService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final String apiKey = dotenv.env['TMDB_API_KEY'] ?? '';

  ApiService() {
    dio.interceptors.add(
      LogInterceptor(request: true, requestBody: true, responseBody: false),
    );
  }

  Future<List<Movie>> getMovies(String endpoint, {int page = 1}) async {
    try {
      final response = await dio.get(
        endpoint,
        queryParameters: {'api_key': apiKey, 'language': 'en-US', 'page': page},
      );

      final results = response.data['results'] as List;

      return results.map((movie) => Movie.fromJson(movie)).toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['status_message'] ?? 'Gagal mengambil data film',
      );
    }
  }

  Future<List<Movie>> getUpcomingMovies({int page = 1}) async {
    try {
      final String today = DateTime.now().toString().split(' ')[0];

      final response = await dio.get(
        '/discover/movie',
        queryParameters: {
          'api_key': apiKey,
          'language': 'en-US',
          'page': page,
          'primary_release_date.gte': today,
          'primary_release_date.lte': '2027-12-31',
          'sort_by': 'popularity.desc',
          'include_adult': false,
        },
      );

      final results = response.data['results'] as List;

      return results
          .map((movie) => Movie.fromJson(movie))
          .where(
            (movie) =>
                movie.posterPath.isNotEmpty &&
                movie.posterPath != '/' &&
                movie.releaseDate.isNotEmpty,
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['status_message'] ??
            'Gagal mengambil data film mendatang',
      );
    }
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final response = await dio.get(
        '/search/movie',
        queryParameters: {
          'api_key': apiKey,
          'language': 'en-US',
          'query': query,
          'page': page,
          'include_adult': false,
        },
      );

      final results = response.data['results'] as List;

      return results.map((movie) => Movie.fromJson(movie)).toList();
    } on DioException catch (e) {
      throw Exception('Gagal mencari film');
    }
  }

  Future<List<Movie>> getMoviesByGenre(int genreId, {int page = 1}) async {
    try {
      final response = await dio.get(
        '/discover/movie',
        queryParameters: {
          'api_key': apiKey,
          'language': 'en-US',
          'page': page,
          'with_genres': genreId,
          'sort_by': 'popularity.desc',
          'include_adult': false,
        },
      );

      final results = response.data['results'] as List;

      return results.map((movie) => Movie.fromJson(movie)).toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['status_message'] ??
            'Gagal mengambil film berdasarkan genre',
      );
    }
  }

  Future<Map<String, dynamic>> getMovieDetail(int id) async {
    try {
      final response = await dio.get(
        '/movie/$id',
        queryParameters: {
          'api_key': apiKey,
          'language': 'en-US',
          'append_to_response': 'credits',
        },
      );

      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['status_message'] ?? 'Gagal mengambil detail film',
      );
    }
  }
}
