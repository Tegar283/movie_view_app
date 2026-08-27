import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/skeleton_loader.dart';
import '../providers/search_provider.dart';
import 'detail.dart';

const bg = Color(0xFF0B0F19);
const cardBg = Color(0xFF151B2B);
const primary = Color(0xFF7C4DFF);
const secondary = Color(0xFFA7ADBB);

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedGenreId;

  final Map<int, String> _movieGenres = const {
    28: 'Action',
    12: 'Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    14: 'Fantasy',
    36: 'History',
    27: 'Horror',
    10402: 'Music',
    9648: 'Mystery',
    10749: 'Romance',
    878: 'Sci-Fi',
    10770: 'TV Movie',
    53: 'Thriller',
    10752: 'War',
    37: 'Western',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchProvider>().search('a');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onGenreSelected(int? genreId, SearchProvider p) {
    setState(() {
      _selectedGenreId = genreId;
      _searchController.clear();
    });

    if (genreId == null) {
      p.search('a');
    } else {
      p.searchByGenre(genreId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SearchProvider>();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        titleSpacing: 16,
        title: Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (query) {
              setState(() {
                _selectedGenreId =
                    null; // Unselect genre chip jika user mengetik
              });
              if (query.isEmpty) {
                p.search('a');
              } else {
                p.search(query);
              }
            },
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Cari Judul Film Di Sini...',
              hintStyle: const TextStyle(color: secondary, fontSize: 14),
              prefixIcon: const Icon(Icons.search_rounded, color: secondary),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, color: secondary),
                      onPressed: () {
                        _searchController.clear();
                        p.search('a');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 16,
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: _selectedGenreId == null,
                  onSelected: (_) => _onGenreSelected(null, p),
                  labelStyle: TextStyle(
                    color: _selectedGenreId == null ? Colors.white : secondary,
                    fontSize: 13,
                    fontWeight: _selectedGenreId == null
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  backgroundColor: Colors.transparent,
                  selectedColor: primary,
                  showCheckmark: false,
                  side: BorderSide(
                    color: _selectedGenreId == null
                        ? primary
                        : const Color(0xFF2A324B),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                ..._movieGenres.entries.map((entry) {
                  final genreId = entry.key;
                  final genreName = entry.value;
                  final isSelected = _selectedGenreId == genreId;

                  return ChoiceChip(
                    label: Text(genreName),
                    selected: isSelected,
                    onSelected: (_) => _onGenreSelected(genreId, p),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : secondary,
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    backgroundColor: Colors.transparent,
                    selectedColor: primary,
                    showCheckmark: false,
                    side: BorderSide(
                      color: isSelected ? primary : const Color(0xFF2A324B),
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 20),
            _buildBody(p),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(SearchProvider p) {
    if (p.loading) {
      return const SkeletonSearch();
    }

    if (p.error != null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text('Gagal memuat film', style: TextStyle(color: secondary)),
        ),
      );
    }

    if (p.results.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.search_off_rounded, color: secondary, size: 48),
              SizedBox(height: 12),
              Text(
                'Film tidak ditemukan',
                style: TextStyle(color: secondary, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    // Grid 3 Kolom
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: p.results.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, i) {
        final movie = p.results[i];

        return Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: movie.posterPath.isNotEmpty
                        ? Image.network(
                            'https://image.tmdb.org/t/p/w185${movie.posterPath}',
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _buildPlaceholder(),
                          )
                        : _buildPlaceholder(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      color: const Color(0xFF151B2B),
      child: const Center(
        child: Icon(Icons.movie_outlined, color: secondary, size: 28),
      ),
    );
  }
}
