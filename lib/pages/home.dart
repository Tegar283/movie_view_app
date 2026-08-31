import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/skeleton_loader.dart';
import '../providers/search_provider.dart';
import 'detail.dart';
import 'favorite.dart';
import 'search.dart';
import 'see_all.dart';
import 'see_top_rated.dart';
import 'upcoming.dart';

const bg = Color(0xFF0B0F19);
const primary = Color(0xFF7C4DFF);
const yellow = Color(0xFFFFC107);
const secondary = Color(0xFFA7ADBB);
const cardBg = Color(0xFF151B2B);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final ScrollController _popularScrollController = ScrollController();
  final PageController _topRatedPageController = PageController();
  int _topRatedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<MovieProvider>().loadMovies());

    _popularScrollController.addListener(() {
      if (_popularScrollController.position.pixels >=
          _popularScrollController.position.maxScrollExtent - 200) {
        context.read<MovieProvider>().loadMorePopular();
      }
    });
  }

  @override
  void dispose() {
    _popularScrollController.dispose();
    _topRatedPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MovieProvider>();

    final List<Widget> pages = [
      _body(p),
      const SearchPage(),
      const FavoritePage(),
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: _selectedIndex == 0
          ? AppBar(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              automaticallyImplyLeading: false,
              titleSpacing: 16,
              title: Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MovieView',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'View Information for all the movies.',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedIndex = 1;
                      });
                    },
                    icon: const Icon(
                      Icons.search_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            )
          : null,

      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF151B2B),
        selectedItemColor: primary,
        unselectedItemColor: secondary,
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (_selectedIndex == index) {
            if (index == 0) {
              context.read<MovieProvider>().loadMovies();
            }

            if (index == 1) {
              context.read<SearchProvider>().search('a');
            }

            setState(() {});
            return;
          }

          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_rounded),
            label: 'Favorite',
          ),
        ],
      ),
    );
  }

  Widget _body(MovieProvider p) {
    if (p.isLoading && p.nowPlaying.isEmpty) {
      return const SkeletonHomeBody();
    }

    if (p.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white54, size: 55),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat film',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: p.loadMovies,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: primary,
      backgroundColor: cardBg,
      onRefresh: () async {
        await p.loadMovies();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 16, bottom: 16),
        children: [
          _topRatedBanner(p.topRated),

          const SizedBox(height: 24),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _section('Now Playing', p.nowPlaying),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _sectionPopular(
              'Popular',
              p.popular,
              p.isLoadingMorePopular,
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _sectionTopRated('Top Rated', p.topRated),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _sectionComingSoon('Coming Soon', p.upcoming),
          ),
        ],
      ),
    );
  }

  Widget _topRatedBanner(List<Movie> movies) {
    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(
          height: 250,
          child: PageView.builder(
            controller: _topRatedPageController,
            itemCount: movies.length > 5 ? 5 : movies.length,
            onPageChanged: (index) {
              setState(() {
                _topRatedIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final movie = movies[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    image: DecorationImage(
                      image: NetworkImage(
                        'https://image.tmdb.org/t/p/w780${movie.posterPath}',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 16,
                          left: 18,
                          child: Text(
                            '#${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          right: 18,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: yellow,
                                  size: 22,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  movie.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 22,
                          child: Text(
                            movie.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(movies.length > 5 ? 5 : movies.length, (
            index,
          ) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _topRatedIndex == index ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _topRatedIndex == index ? primary : Colors.white38,
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _section(String title, List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SeeAllPage(title: title, movies: movies),
                ),
              ),
              child: const Text('See All →', style: TextStyle(color: primary)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 295,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (_, i) => _movieCard(movies[i]),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _sectionTopRated(String title, List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TopRatedRankingPage(movies: movies),
                ),
              ),
              child: const Text('See All →', style: TextStyle(color: primary)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 295,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (_, i) => _movieCard(movies[i]),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _sectionPopular(String title, List<Movie> movies, bool isLoadingMore) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SeeAllPage(title: title, movies: movies),
                ),
              ),
              child: const Text('See All →', style: TextStyle(color: primary)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 295,
          child: ListView.builder(
            controller: _popularScrollController,
            scrollDirection: Axis.horizontal,
            itemCount: movies.length + (isLoadingMore ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == movies.length) {
                return const SkeletonMovieCard(opacity: 0.3);
              }
              return _movieCard(movies[i]);
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _sectionComingSoon(String title, List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UpcomingPage()),
              ),
              child: const Text('See All →', style: TextStyle(color: primary)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 295,
          child: movies.isEmpty
              ? ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  itemBuilder: (_, _) {
                    return const SkeletonMovieCard(opacity: 0.3);
                  },
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: movies.length,
                  itemBuilder: (_, i) => _comingSoonCard(movies[i]),
                ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _movieCard(Movie movie) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
      ),
      child: Container(
        width: 155,
        margin: const EdgeInsets.only(right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Hero(
                    tag: 'movie_${movie.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: const Color(0xFF151B2B),
                          child: const Center(
                            child: Icon(
                              Icons.movie_outlined,
                              color: Colors.white38,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(top: 8, right: 8, child: _rating(movie.rating)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              movie.releaseDate.length >= 4
                  ? movie.releaseDate.substring(0, 4)
                  : 'Unknown',
              style: const TextStyle(color: secondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _comingSoonCard(Movie movie) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
      ),
      child: Container(
        width: 155,
        margin: const EdgeInsets.only(right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Hero(
                    tag: 'coming_${movie.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: cardBg,
                          child: const Center(
                            child: Icon(
                              Icons.movie_outlined,
                              color: Colors.white38,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _viewCount(movie.popularity),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              movie.releaseDate.length >= 4
                  ? movie.releaseDate.substring(0, 4)
                  : 'Unknown',
              style: const TextStyle(color: secondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rating(double value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: yellow, size: 15),
          const SizedBox(width: 3),
          Text(
            value.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _viewCount(double popularity) {
  String value;

  if (popularity >= 1000000) {
    value = '${(popularity / 1000000).toStringAsFixed(1)}M';
  } else if (popularity >= 1000) {
    value = '${(popularity / 1000).toStringAsFixed(1)}K';
  } else {
    value = popularity.toStringAsFixed(0);
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.visibility_rounded, color: Colors.white, size: 15),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
