import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/domain/repositories/movie_repository.dart';

class GetSavedMovies {
  final MovieRepository repo;
  GetSavedMovies(this.repo);
  Future<List<MovieEntity>> call() => repo.getSavedMovies();
}
