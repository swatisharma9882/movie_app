import 'package:untitled/domain/repositories/movie_repository.dart';

class ToggleBookmark {
  final MovieRepository repo;
  ToggleBookmark(this.repo);
  Future<void> call(int id, bool bookmarked) => repo.toggleBookmark(id, bookmarked);
}

