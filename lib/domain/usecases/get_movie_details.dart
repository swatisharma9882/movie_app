

import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/domain/repositories/movie_repository.dart';

class GetMovieDetails {
  final MovieRepository repo;
  GetMovieDetails(this.repo);
  Future<MovieEntity> call(int id) => repo.getDetails(id);
}
