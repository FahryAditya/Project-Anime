import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme.dart';
import '../api_anillist.dart';
import '../models/anime.dart';
import '../widgets/shimmer_loading.dart';
import 'detail_page.dart';

class SeasonDetailPage extends StatefulWidget {
  final String season;
  final int year;

  const SeasonDetailPage({
    super.key,
    required this.season,
    required this.year,
  });

  @override
  State<SeasonDetailPage> createState() => _SeasonDetailPageState();
}

class _SeasonDetailPageState extends State<SeasonDetailPage> {
  List<Anime> _animes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSeasonAnime();
  }

  Future<void> _loadSeasonAnime() async {
    setState(() => _isLoading = true);

    // Delay 5 detik untuk loading
    await Future.delayed(const Duration(seconds: 5));

    try {
      final data = await AniListAPI.getTrendingAnime(perPage: 50);
      final animes = data.map((e) => Anime.fromJson(e)).toList();
      
      final seasonAnimes = animes.where((anime) {
        return anime.season == widget.season && anime.seasonYear == widget.year;
      }).toList();

      if (mounted) {
        setState(() {
          _animes = seasonAnimes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.season} ${widget.year}'),
      ),
      body: _isLoading
          ? const ShimmerGrid(itemCount: 12)
          : _animes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 64, color: AppTheme.textSecondary),
                      const SizedBox(height: 16),
                      const Text('No anime found for this season'),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadSeasonAnime,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.55,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _animes.length,
                    itemBuilder: (context, index) {
                      final anime = _animes[index];
                      return _buildAnimeCard(anime);
                    },
                  ),
                ),
    );
  }

  Widget _buildAnimeCard(Anime anime) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailPage(animeId: anime.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: anime.coverImage,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                      color: AppTheme.card,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                  if (anime.score != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 10, color: Colors.amber),
                            const SizedBox(width: 2),
                            Text(
                              (anime.score! / 10).toStringAsFixed(1),
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              anime.titleEnglish ?? anime.titleRomaji,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}