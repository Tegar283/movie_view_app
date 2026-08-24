import 'package:dio/dio.dart';
import '../models/movie.dart';

class ApiService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final String apiKey = 'MASUKKAN_API_KEY_KAMU';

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
}
