import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/domain/repositories/movie_repository.dart';

class GetTrendingMovies {
  final MovieRepository repo;
  GetTrendingMovies(this.repo);
  Future<List<MovieEntity>> call() => repo.fetchTrending();
}
