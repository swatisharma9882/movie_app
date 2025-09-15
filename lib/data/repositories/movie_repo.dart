import 'package:untitled/data/datasources/local/movie_local_datasources.dart';
import 'package:untitled/data/datasources/remote/tmdb_remote_datasources.dart';
import 'package:untitled/data/models/movie_model.dart';
import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/domain/repositories/movie_repository.dart';

class MovieRepositoryImpl implements MovieRepository {
  final TmdbRemoteDataSource remote;
  final MovieLocalDataSource local;

  MovieRepositoryImpl({required this.remote, required this.local});

  @override
  Future<List<MovieEntity>> fetchTrending() async {
    final res = await remote.fetchTrending(1);
    print('res $res');
    await local.cacheMovies(res.results);
    return res.results.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<MovieEntity>> fetchNowPlaying() async {
    final res = await remote.fetchNowPlaying(1);
    await local.cacheMovies(res.results);
    return res.results.map((m) => m.toEntity()).toList();
  }

  @override
  Future<MovieEntity> getDetails(int id) async {
    final remoteDetail = await remote.getMovieDetails(id);
    final mm = MovieModel(
      id: remoteDetail.id,
      title: remoteDetail.title,
      posterPath: remoteDetail.posterPath,
      backdropPath: remoteDetail.backdropPath,
      overview: remoteDetail.overview,
      releaseDate: remoteDetail.releaseDate,
      voteAverage: null,
      voteCount: null,
    );
    await local.cacheMovies([mm]);
    return mm.toEntity();
  }

  @override
  Future<List<MovieEntity>> searchMovies(String query) async {
    final res = await remote.searchMovies(query, 1);
    return res.results.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> toggleBookmark(int id, bool bookmarked) => local.setBookmark(id, bookmarked);

@override
Future<List<MovieEntity>> getSavedMovies() async {
  final saved = await local.getSavedMovies();
  return saved.map((c) => MovieEntity.fromCached(c)).toList();
}
}

extension on MovieModel {
  MovieEntity toEntity() {
    return MovieEntity(
      id: id,
      title: title ?? '',
      posterPath: posterPath,
      backdropPath: backdropPath,
      overview: overview,
      releaseDate: releaseDate,
      voteAverage: voteAverage,
    );
  }
}
