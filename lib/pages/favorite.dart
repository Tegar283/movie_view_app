import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/skeleton_loader.dart';
import '../models/movie.dart';
import '../providers/favorite_provider.dart';
import 'detail.dart';

const bg = Color(0xFF0B0F19);
const yellow = Color(0xFFFFC107);
const secondary = Color(0xFFA7ADBB);

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final favProvider = context.watch<FavoriteProvider>();
    final favorites = favProvider.favorites;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        title: const Text('Favorite Movies'),
      ),
      body: RefreshIndicator(
        color: primary,
        backgroundColor: const Color(0xFF151B2B),
        onRefresh: () async {
          await favProvider.loadFavorites();
        },
        child: favProvider.isLoading
            ? const SkeletonFavorite()
            : favorites.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 250,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.movie_outlined, color: secondary, size: 100),
                        SizedBox(height: 20),
                        Text(
                          'Belum ada film favorit',
                          style: TextStyle(color: secondary, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final movie = favorites[index];
                  return _favoriteCard(context, movie);
                },
              ),
      ),
    );
  }

  Widget _favoriteCard(BuildContext context, Movie movie) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: const Color(0xFF151B2B),
                  child: const Center(
                    child: Icon(Icons.movie_outlined, color: Colors.white38),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: yellow, size: 16),
              const SizedBox(width: 4),
              Text(
                movie.rating.toStringAsFixed(1),
                style: const TextStyle(color: secondary, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
