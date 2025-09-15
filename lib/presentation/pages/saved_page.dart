import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/presentation/providers.dart';
import 'package:untitled/presentation/widgets/movie_card.dart';

class SavedMoviesNotifier extends StateNotifier<List<MovieEntity>> {
  final Ref ref;
  SavedMoviesNotifier(this.ref) : super([]) {
    _loadSavedMovies();
  }

  Future<void> _loadSavedMovies() async {
    final movies = await ref.read(getSavedProvider).call();
    state = movies;
  }

  Future<void> add(MovieEntity movie) async {
    await ref.read(toggleBookmarkProvider).call(movie.id, true);
    if (!state.any((m) => m.id == movie.id)) {
      state = [...state, movie];
    }
  }

  Future<void> remove(int movieId) async {
    await ref.read(toggleBookmarkProvider).call(movieId, false);
    state = state.where((m) => m.id != movieId).toList();
  }
}

final savedMoviesProvider =
StateNotifierProvider<SavedMoviesNotifier, List<MovieEntity>>(
      (ref) => SavedMoviesNotifier(ref),
);

class SavedPage extends ConsumerWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(savedMoviesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Bookmarked',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: list.isEmpty
          ? const Center(child: Text('No saved movies'))
          : GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.6,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: list.length,
        itemBuilder: (_, i) => GestureDetector(
          onTap: () =>
              Navigator.pushNamed(context, '/movie/${list[i].id}'),
          child: MovieCard(movie: list[i]),
        ),
      ),
    );
  }
}
