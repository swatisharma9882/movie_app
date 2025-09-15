import 'package:untitled/domain/entities/movie_entity.dart';
import 'package:untitled/domain/repositories/movie_repository.dart';

class GetNowPlaying {
  final MovieRepository repo;
  GetNowPlaying(this.repo);
  Future<List<MovieEntity>> call() => repo.fetchNowPlaying();
}
