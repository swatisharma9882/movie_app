import 'package:untitled/domain/entities/movie_entity.dart';

abstract class MovieRepository {
  Future<List<MovieEntity>> fetchTrending();
  Future<List<MovieEntity>> fetchNowPlaying();
  Future<MovieEntity> getDetails(int id);
  Future<List<MovieEntity>> searchMovies(String query);
  Future<void> toggleBookmark(int id, bool bookmarked);
  Future<List<MovieEntity>> getSavedMovies();
}
