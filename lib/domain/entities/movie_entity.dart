import 'package:untitled/data/datasources/local/app_db.dart';
import 'package:untitled/data/models/movie_model.dart';
class MovieEntity {
  final int id;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String? overview;
  final String? releaseDate;
  final double? voteAverage;
  final bool bookmarked;

  MovieEntity({
    required this.id,
    required this.title,
    this.posterPath,
    this.backdropPath,
    this.overview,
    this.releaseDate,
    this.voteAverage,
    this.bookmarked = false,
  });

  factory MovieEntity.fromCached(CachedMovie c) => MovieEntity(
    id: c.id,
    title: c.title ?? '',
    posterPath: c.posterPath,
    backdropPath: c.backdropPath,
    overview: c.overview,
    releaseDate: c.releaseDate,
    voteAverage: c.voteAverage,
    bookmarked: c.bookmarked,
  );



}

extension MovieEntityX on MovieEntity {
  MovieModel toModel() => MovieModel(
    id: id,
    title: title,
    posterPath: posterPath,
    backdropPath: backdropPath,
    overview: overview,
    releaseDate: releaseDate,
    voteAverage: voteAverage ?? 0,
    voteCount: 0,
  );
}

