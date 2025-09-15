import 'package:untitled/core/network/tmdb_api_client.dart';
import 'package:untitled/data/models/movie_model.dart';

abstract class TmdbRemoteDataSource {
  Future<MovieListResponse> fetchTrending(int page);
  Future<MovieListResponse> fetchNowPlaying(int page);
  Future<MovieListResponse> searchMovies(String query, int page);
  Future<MovieDetailModel> getMovieDetails(int id);
}

class TmdbRemoteDataSourceImpl implements TmdbRemoteDataSource {
  final TmdbApiClient api;
  TmdbRemoteDataSourceImpl(this.api);

  @override
  Future<MovieListResponse> fetchTrending(int page) => api.getTrending(page);

  @override
  Future<MovieListResponse> fetchNowPlaying(int page) => api.getNowPlaying(page);

  @override
  Future<MovieListResponse> searchMovies(String query, int page) => api.searchMovies(query, page);

  @override
  Future<MovieDetailModel> getMovieDetails(int id) => api.getMovieDetails(id);
}
