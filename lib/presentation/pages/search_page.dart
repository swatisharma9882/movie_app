import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:untitled/core/constant.dart';
import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/presentation/providers.dart';
import 'package:untitled/utils/debounce.dart';

final searchStateProvider = StateNotifierProvider<SearchNotifier, AsyncValue<List<MovieEntity>>>((ref) {
  return SearchNotifier(ref);
});

class SearchNotifier extends StateNotifier<AsyncValue<List<MovieEntity>>> {
  final Ref ref;
  SearchNotifier(this.ref) : super(const AsyncValue.data([]));

  Future<void> search(String q) async {
    if (q.trim().isEmpty) {
      clearSearch();
      return;
    }

    state = const AsyncValue.loading();
    try {
      final results = await ref.read(searchMoviesProvider).call(q);

      await ref.read(localDataSourceProvider).cacheMovies(
        results.map((e) => e.toModel()).toList(),
      );

      state = AsyncValue.data(results);
    } catch (e) {
      debugPrint("[SearchNotifier] Remote search failed: $e");

      final local = ref.read(localDataSourceProvider);
      final cached = await local.getSavedMovies();
      final filtered = cached
          .map((c) => MovieEntity.fromCached(c))
          .where((m) => m.title.toLowerCase().contains(q.toLowerCase()))
          .toList();

      state = AsyncValue.data(filtered);
    }
  }

  void clearSearch() {
    state = const AsyncValue.data([]); // reset to empty
  }
}



class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 500);

  @override
  void dispose() {
    _controller.dispose();
    ref.read(searchStateProvider.notifier).clearSearch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchStateProvider);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'Search movies...',
            hintStyle: GoogleFonts.montserrat(fontSize: 12,fontWeight: FontWeight.w400),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), // rounded corners
              borderSide: const BorderSide(color: Colors.grey, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 1.8),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey, width: 1.2),
            ),
          ),
          onChanged: (val) => _debouncer(
                () => ref.read(searchStateProvider.notifier).search(val),
          ),
        ),
      ),
      body: state.when(
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(8),
          itemBuilder: (_, i) {
            final m = list[i];
            return ListTile(
              leading: m.posterPath != null ? Image.network('${Constants.tmdbImageBase}/w92${m.posterPath}') : null,
              title: Text(m.title,style: GoogleFonts.montserrat(fontSize: 12,fontWeight: FontWeight.w400),),
              subtitle: Text(m.releaseDate ?? '',style: GoogleFonts.montserrat(fontSize: 10,fontWeight: FontWeight.w400),),
              onTap: () => Navigator.pushNamed(context, '/movie/${m.id}'),
            );
          },
          separatorBuilder: (_, __) => const Divider(),
          itemCount: list.length,
        ),
        loading: () =>Center(child:  LoadingAnimationWidget.fourRotatingDots(
          color: Colors.deepPurpleAccent,
          size: 40,
        ),),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
