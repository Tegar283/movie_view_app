import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/skeleton_loader.dart';
import '../models/movie.dart';
import '../providers/favorite_provider.dart';
import 'detail.dart';

const bg = Color(0xFF0B0F19);
const primary = Color(0xFF7C4DFF);
const yellow = Color(0xFFFFC107);
const secondary = Color(0xFFA7ADBB);
const cardBg = Color(0xFF151B2B);

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  bool _isSelecting = false;

  final Set<int> _selectedMovies = {};

  @override
  Widget build(BuildContext context) {
    final favProvider = context.watch<FavoriteProvider>();
    final favorites = favProvider.favorites;

    final bool isAllSelected =
        favorites.isNotEmpty && _selectedMovies.length == favorites.length;

    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,

        title: Text(
          _isSelecting
              ? '${_selectedMovies.length} Dipilih'
              : 'Favorite Movies',
        ),

        actions: [
          if (!_isSelecting)
            IconButton(
              tooltip: 'Hapus',
              onPressed: favorites.isEmpty
                  ? null
                  : () {
                      setState(() {
                        _isSelecting = true;
                        _selectedMovies.clear();
                      });
                    },
              icon: const Icon(Icons.delete_outline_rounded),
            )
          else ...[
            IconButton(
              tooltip: 'Batal',
              onPressed: () {
                setState(() {
                  _isSelecting = false;
                  _selectedMovies.clear();
                });
              },
              icon: const Icon(Icons.close_rounded),
            ),

            // Tombol hapus
            IconButton(
              tooltip: 'Hapus yang dipilih',
              onPressed: _selectedMovies.isEmpty
                  ? null
                  : () async {
                      await _deleteSelected(context);
                    },
              icon: const Icon(Icons.delete_rounded),
            ),
          ],
        ],
      ),

      body: favProvider.isLoading
          ? const SkeletonFavorite()
          : favorites.isEmpty
          ? _emptyState(context, favProvider)
          : Column(
              children: [
                if (_isSelecting)
                  Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: const BoxDecoration(color: cardBg),
                    child: Row(
                      children: [
                        Checkbox(
                          value: isAllSelected,
                          activeColor: primary,
                          checkColor: Colors.white,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selectedMovies
                                  ..clear()
                                  ..addAll(favorites.map((movie) => movie.id));
                              } else {
                                _selectedMovies.clear();
                              }
                            });
                          },
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Select All',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        if (_selectedMovies.isNotEmpty)
                          Text(
                            '${_selectedMovies.length}/${favorites.length}',
                            style: const TextStyle(
                              color: secondary,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),

                Expanded(
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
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
              ],
            ),
    );
  }

  Widget _favoriteCard(BuildContext context, Movie movie) {
    final bool isSelected = _selectedMovies.contains(movie.id);

    return GestureDetector(
      onTap: () {
        if (_isSelecting) {
          setState(() {
            if (isSelected) {
              _selectedMovies.remove(movie.id);
            } else {
              _selectedMovies.add(movie.id);
            }
          });
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
          );
        }
      },
      onLongPress: () {
        if (!_isSelecting) {
          setState(() {
            _isSelecting = true;
            _selectedMovies.add(movie.id);
          });
        }
      },
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                      return Container(
                        color: cardBg,
                        child: const Center(
                          child: Icon(
                            Icons.movie_outlined,
                            color: Colors.white38,
                            size: 45,
                          ),
                        ),
                      );
                    },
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

          if (_isSelecting)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.75),
                  shape: BoxShape.circle,
                ),
                child: Checkbox(
                  value: isSelected,
                  activeColor: primary,
                  checkColor: Colors.white,
                  shape: const CircleBorder(),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedMovies.add(movie.id);
                      } else {
                        _selectedMovies.remove(movie.id);
                      }
                    });
                  },
                ),
              ),
            ),

          if (_isSelecting && isSelected)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primary, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context, FavoriteProvider favProvider) {
    return RefreshIndicator(
      color: primary,
      backgroundColor: cardBg,
      onRefresh: () async {
        await favProvider.loadFavorites();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: const Center(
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
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteSelected(BuildContext context) async {
    if (_selectedMovies.isEmpty) return;

    final count = _selectedMovies.length;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardBg,
          title: const Text(
            'Hapus Film?',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus $count film dari favorit?',
            style: const TextStyle(color: secondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal', style: TextStyle(color: secondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primary),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await context.read<FavoriteProvider>().deleteFavorites(_selectedMovies);

    if (!mounted) return;

    setState(() {
      _selectedMovies.clear();
      _isSelecting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$count film berhasil dihapus'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
