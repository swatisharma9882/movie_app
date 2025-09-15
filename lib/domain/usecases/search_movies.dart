

import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/domain/repositories/movie_repository.dart';

class SearchMovies {
  final MovieRepository repo;
  SearchMovies(this.repo);
  Future<List<MovieEntity>> call(String query) => repo.searchMovies(query);
}
