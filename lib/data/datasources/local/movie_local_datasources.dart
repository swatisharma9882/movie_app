import 'package:drift/drift.dart';
import 'package:untitled/data/datasources/local/app_db.dart';
import 'package:untitled/data/models/movie_model.dart';
import 'package:untitled/domain/entities/movie_entity.dart';

abstract class MovieLocalDataSource {
  Future<void> cacheMovies(List<MovieModel> movies);
  Stream<List<CachedMovie>> watchCachedMovies();
  Future<void> setBookmark(int id, bool bookmarked);
  Future<List<CachedMovie>> getSavedMovies();
  Future<CachedMovie?> getCachedMovieById(int id);
}

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  final AppDatabase db;
  MovieLocalDataSourceImpl(this.db);

  CachedMoviesCompanion _toCompanion(MovieModel m) => CachedMoviesCompanion(
    id: Value(m.id),
    title: Value(m.title),
    posterPath: Value(m.posterPath),
    backdropPath: Value(m.backdropPath),
    overview: Value(m.overview),
    releaseDate: Value(m.releaseDate),
    voteAverage: Value(m.voteAverage),
    voteCount: Value(m.voteCount),
  );

  @override
  Future<void> cacheMovies(List<MovieModel> movies) async {
    final comps = movies.map(_toCompanion).toList();
    await db.upsertMovies(comps);
  }

  Future<List<MovieEntity>> getCachedMovies() async {
    final cached = await db.getAllMovies(); // List<CachedMovie>
    return cached.map((c) => MovieEntity.fromCached(c)).toList();
  }

  @override
  Stream<List<CachedMovie>> watchCachedMovies() => db.watchAllMovies();

  @override
  Future<void> setBookmark(int id, bool bookmarked) => db.updateBookmark(id, bookmarked);

  @override
  Future<List<CachedMovie>> getSavedMovies() async {
    final all = await db.getAllMovies();
    return all.where((m) => m.bookmarked).toList();
  }


  Future<MovieEntity?> getCachedMovieEntityById(int id) async {
    final cached = await getCachedMovieById(id);
    if (cached == null) return null;
    return MovieEntity.fromCached(cached);
  }

  @override
  Future<CachedMovie?> getCachedMovieById(int id) => db.getMovieById(id);
}
