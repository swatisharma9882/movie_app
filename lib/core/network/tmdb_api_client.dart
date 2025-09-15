import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import 'package:untitled/data/models/movie_model.dart';
part 'tmdb_api_client.g.dart';

@RestApi()
abstract class TmdbApiClient {
  factory TmdbApiClient(Dio dio, {String baseUrl}) = _TmdbApiClient;

  @GET('/trending/movie/day')
  Future<MovieListResponse> getTrending(@Query('page') int page);

  @GET('/movie/now_playing')
  Future<MovieListResponse> getNowPlaying(@Query('page') int page);

  @GET('/search/movie')
  Future<MovieListResponse> searchMovies(@Query('query') String query, @Query('page') int page);

  @GET('/movie/{movie_id}')
  Future<MovieDetailModel> getMovieDetails(@Path('movie_id') int id);
}
