import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/skeleton_loader.dart';
import 'detail.dart';

const bg = Color(0xFF0B0F19);
const cardBg = Color(0xFF151B2B);
const primary = Color(0xFF7C4DFF);
const secondary = Color(0xFFA7ADBB);
const yellow = Color(0xFFFFC107);

class SeeAllPage extends StatefulWidget {
  final String title;
  final List<Movie> movies;

  const SeeAllPage({super.key, required this.title, required this.movies});

  @override
  State<SeeAllPage> createState() => _SeeAllPageState();
}

class _SeeAllPageState extends State<SeeAllPage> {
  final ScrollController _scrollController = ScrollController();

  bool _isRefreshing = false;

  bool get isPopular => widget.title.toLowerCase().contains('popular');

  bool get isNowPlaying => widget.title.toLowerCase().contains('now playing');

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final p = context.read<MovieProvider>();

      if (isPopular) {
        if (!p.isLoadingMorePopular && p.hasMorePopular) {
          p.loadMorePopular();
        }
      }

      if (isNowPlaying) {
        if (!p.isLoadingMoreNowPlaying && p.hasMoreNowPlaying) {
          p.loadMoreNowPlaying();
        }
      }
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _isRefreshing = true;
    });

    await context.read<MovieProvider>().loadMovies();

    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MovieProvider>();

    final movieList = isPopular
        ? p.popular
        : isNowPlaying
        ? p.nowPlaying
        : widget.movies;

    final isLoadingMore = isPopular
        ? p.isLoadingMorePopular
        : isNowPlaying
        ? p.isLoadingMoreNowPlaying
        : false;

    final showSkeleton = _isRefreshing || (p.isLoading && movieList.isEmpty);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        color: primary,
        backgroundColor: cardBg,
        onRefresh: _refresh,
        child: showSkeleton
            ? const SkeletonSeeAll()
            : GridView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.62,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: movieList.length + (isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == movieList.length) {
                    return const Center(
                      child: CircularProgressIndicator(color: primary),
                    );
                  }

                  return _buildMovieCard(context, movieList[index]);
                },
              ),
      ),
    );
  }

  Widget _buildMovieCard(BuildContext context, Movie movie) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: movie.posterPath.isNotEmpty
                      ? Image.network(
                          'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            return _buildPlaceholder();
                          },
                        )
                      : _buildPlaceholder(),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: yellow, size: 14),
                        const SizedBox(width: 3),
                        Text(
                          movie.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            movie.releaseDate.length >= 4
                ? movie.releaseDate.substring(0, 4)
                : 'Unknown',
            style: const TextStyle(color: secondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: cardBg,
      child: const Center(
        child: Icon(Icons.movie_outlined, color: secondary, size: 36),
      ),
    );
  }
}
