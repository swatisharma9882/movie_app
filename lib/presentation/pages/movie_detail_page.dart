import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:share_plus/share_plus.dart';
import 'package:untitled/core/constant.dart';
import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/presentation/pages/saved_page.dart';
import 'package:untitled/presentation/providers.dart';

final movieDetailsProvider = FutureProvider.family<MovieEntity, int>((ref, id) async {
  try {
    final movie = await ref.read(getMovieDetailsProvider).call(id);

    await ref.read(localDataSourceProvider).cacheMovies([movie.toModel()]);

    return movie;
  } catch (e) {
    debugPrint('[MovieDetail] Network failed: $e');

    final cached = await ref.read(localDataSourceProvider).getCachedMovieEntityById(id);
    if (cached != null) return cached;

    rethrow;
  }
});

class MovieDetailPage extends ConsumerWidget {
  final int id;
  const MovieDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(movieDetailsProvider(id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Movies',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: provider.when(
        data: (m) {
          final savedList = ref.watch(savedMoviesProvider);
          final isSaved = savedList.any((movie) => movie.id == m.id);

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (m.backdropPath != null)
                  CachedNetworkImage(
                    imageUrl: '${Constants.tmdbImageBase}/w780${m.backdropPath}',
                    height: 200,
                    fit: BoxFit.cover,
                  )
                else
                  Container(height: 200, color: Colors.grey),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.title,
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        m.overview ?? 'No overview',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              if (isSaved) {
                                await ref.read(savedMoviesProvider.notifier).remove(m.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Removed from bookmarks')),
                                );
                              } else {
                                await ref.read(savedMoviesProvider.notifier).add(m);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Bookmarked')),
                                );
                              }
                            },
                            icon: Icon(
                              isSaved ? Icons.bookmark_remove : Icons.bookmark_add,
                              size: 15,
                            ),
                            label: Text(
                              isSaved ? 'Remove Bookmark' : 'Add Bookmark',
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final link = 'myapp://movie/${m.id}';
                              final params = ShareParams(
                                text: 'Check this movie: $link',
                                subject: m.title,
                              );
                              await SharePlus.instance.share(params);
                            },
                            icon: const Icon(Icons.share, size: 15),
                            label: Text(
                              'Share',
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => Center(
          child: LoadingAnimationWidget.fourRotatingDots(
            color: Colors.deepPurpleAccent,
            size: 40,
          ),
        ),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
