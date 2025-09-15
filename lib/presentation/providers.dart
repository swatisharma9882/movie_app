import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:untitled/core/network/dio_client.dart';
import 'package:untitled/core/network/tmdb_api_client.dart';
import 'package:untitled/data/datasources/local/app_db.dart';
import 'package:untitled/data/datasources/local/movie_local_datasources.dart';
import 'package:untitled/data/datasources/remote/tmdb_remote_datasources.dart';
import 'package:untitled/data/repositories/movie_repo.dart';
import 'package:untitled/domain/usecases/get_movie_details.dart';
import 'package:untitled/domain/usecases/get_now_playing.dart';
import 'package:untitled/domain/usecases/get_save_movies.dart';
import 'package:untitled/domain/usecases/get_trending_movies.dart';
import 'package:untitled/domain/usecases/search_movies.dart';
import 'package:untitled/domain/usecases/toggle_bookmark.dart';

final dioProvider = Provider((ref) {
  final key = dotenv.env['TMDB_API_KEY'] ?? '';
  print('[dioProvider] TMDB_API_KEY = $key');
  return createDioClient(apiKey: key);
});

final tmdbApiClientProvider = Provider<TmdbApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  return TmdbApiClient(dio);
});

final dbProvider = Provider((ref) => AppDatabase());

final remoteDataSourceProvider = Provider<TmdbRemoteDataSource>((ref) {
  final api = ref.watch(tmdbApiClientProvider);
  return TmdbRemoteDataSourceImpl(api);
});

final localDataSourceProvider = Provider((ref) {
  final db = ref.watch(dbProvider);
  return MovieLocalDataSourceImpl(db);
});

final movieRepositoryProvider = Provider((ref) {
  final remote = ref.watch(remoteDataSourceProvider);
  final local = ref.watch(localDataSourceProvider);
  return MovieRepositoryImpl(remote: remote, local: local);
});


final getTrendingProvider = Provider((ref) => GetTrendingMovies(ref.watch(movieRepositoryProvider)));
final getNowPlayingProvider = Provider((ref) => GetNowPlaying(ref.watch(movieRepositoryProvider)));
final getMovieDetailsProvider = Provider((ref) => GetMovieDetails(ref.watch(movieRepositoryProvider)));
final searchMoviesProvider = Provider((ref) => SearchMovies(ref.watch(movieRepositoryProvider)));
final toggleBookmarkProvider = Provider((ref) => ToggleBookmark(ref.watch(movieRepositoryProvider)));
final getSavedProvider = Provider((ref) => GetSavedMovies(ref.watch(movieRepositoryProvider)));
