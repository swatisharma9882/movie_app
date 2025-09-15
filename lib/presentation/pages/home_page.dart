import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/presentation/providers.dart';
import 'package:untitled/presentation/widgets/movie_card.dart';

final homeStateProvider = StateNotifierProvider<HomeNotifier, AsyncValue<List<MovieEntity>>>((ref) {
  return HomeNotifier(ref);
});

class HomeNotifier extends StateNotifier<AsyncValue<List<MovieEntity>>> {
  final Ref ref;
  HomeNotifier(this.ref) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();

    try {
      final trending = await ref.read(getTrendingProvider)();
      state = AsyncValue.data(trending);

      await ref.read(localDataSourceProvider).cacheMovies(
        trending.map((e) => e.toModel()).toList(),
      );
    } catch (e, st) {
      debugPrint('[HomeNotifier] Network failed: $e');
      try {
        final cached = await ref.read(localDataSourceProvider).getCachedMovies();
        if (cached.isNotEmpty) {
          state = AsyncValue.data(cached);
        } else {
          state = AsyncValue.error(e, st);
        }
      } catch (dbError, dbSt) {
        state = AsyncValue.error(dbError, dbSt);
      }
    }

  }
}


class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);

    return Scaffold(
      appBar: AppBar(
        title:  Text('Movies',style: GoogleFonts.montserrat(fontSize: 22,color: Colors.black,fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.bookmark), onPressed: () => Navigator.pushNamed(context, '/saved')),
          IconButton(icon: const Icon(Icons.search_rounded), onPressed: () => Navigator.pushNamed(context, '/search')),
        ],
      ),
      body: state.when(
        data: (movies) => RefreshIndicator(
          onRefresh: () => ref.read(homeStateProvider.notifier).load(),
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
               Text('Trending',style: GoogleFonts.montserrat(fontSize: 20,color: Colors.black,fontWeight: FontWeight.bold),),
              const SizedBox(height: 12),
              SizedBox(
                height: 260,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: movies.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final m = movies[idx];
                    return GestureDetector(
                      onTap: () {
                          Navigator.pushNamed(context, '/movie/${m.id}');
                      },

                      child: MovieCard(movie: m),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        loading: () =>  Center(child:  LoadingAnimationWidget.fourRotatingDots(
          color: Colors.deepPurpleAccent,
          size: 40,
        ),),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
