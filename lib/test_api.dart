import 'services/api.dart';

Future<void> testApi() async {
  final api = ApiService();

  try {
    final movies = await api.getMovies('/movie/popular');

    print('Jumlah film: ${movies.length}');
    print('Film pertama: ${movies.first.title}');
  } catch (e) {
    print('ERROR: $e');
  }
}
