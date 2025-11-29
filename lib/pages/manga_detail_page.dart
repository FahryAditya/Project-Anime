import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import '../theme.dart';
import '../api_mangadex.dart';
import '../models/manga.dart';

class MangaDetailPage extends StatefulWidget {
  final String mangaId;

  const MangaDetailPage({super.key, required this.mangaId});

  @override
  State<MangaDetailPage> createState() => _MangaDetailPageState();
}

class _MangaDetailPageState extends State<MangaDetailPage> {
  Map<String, dynamic>? _mangaDetail;
  bool _isLoading = true;
  bool _showFullDescription = false;

  @override
  void initState() {
    super.initState();
    _loadMangaDetail();
  }

  Future<void> _loadMangaDetail() async {
    try {
      final data = await MangaDexAPI.getMangaDetail(widget.mangaId);
      if (mounted) {
        setState(() {
          _mangaDetail = data;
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

  void _shareManga() {
    if (_mangaDetail == null) return;
    final title = _mangaDetail!['attributes']['title']['en'] ?? 'Manga';
    Share.share('Check out $title on MangaDex!\n\nhttps://mangadex.org/title/${widget.mangaId}');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_mangaDetail == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Failed to load manga details')),
      );
    }

    final attributes = _mangaDetail!['attributes'];
    final title = attributes['title']['en'] ?? attributes['title']['ja'] ?? 'Unknown';
    final description = attributes['description']?['en'] ?? 'No description available';
    final status = attributes['status'] ?? 'unknown';
    final tags = attributes['tags'] as List? ?? [];
    
    String coverUrl = '';
    final relationships = _mangaDetail!['relationships'] as List? ?? [];
    for (var rel in relationships) {
      if (rel['type'] == 'cover_art') {
        final fileName = rel['attributes']?['fileName'] ?? '';
        if (fileName.isNotEmpty) {
          coverUrl = 'https://uploads.mangadex.org/covers/${widget.mangaId}/$fileName';
        }
        break;
      }
    }

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            elevation: 0,
            actions: [
              IconButton(icon: const Icon(Icons.share), onPressed: _shareManga),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (coverUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: coverUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(color: AppTheme.card),
                    )
                  else
                    Container(color: AppTheme.card),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                          AppTheme.background,
                        ],
                        stops: const [0.0, 0.7, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (coverUrl.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: coverUrl,
                              width: 120,
                              height: 160,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                width: 120,
                                height: 160,
                                color: AppTheme.card,
                                child: const Icon(Icons.broken_image),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.2),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: _getStatusColor(status)),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _getStatusColor(status)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: tags.take(5).map((tag) {
                        final tagName = tag['attributes']?['name']?['en'] ?? '';
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.accent.withOpacity(0.4)),
                          ),
                          child: Text(tagName, style: const TextStyle(fontSize: 12, color: AppTheme.accent, fontWeight: FontWeight.w600)),
                        );
                      }).toList(),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Synopsis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(
                        _showFullDescription ? description : (description.length > 300 ? '${description.substring(0, 300)}...' : description),
                        style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.6),
                      ),
                      if (description.length > 300)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: InkWell(
                            onTap: () => setState(() => _showFullDescription = !_showFullDescription),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.accent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _showFullDescription ? 'Show Less' : 'Read More',
                                    style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    _showFullDescription ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                    color: AppTheme.accent,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'ongoing':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'hiatus':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return AppTheme.accent;
    }
  }
}