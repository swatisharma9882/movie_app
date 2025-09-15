import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_db.g.dart';

class CachedMovies extends Table {
  IntColumn get id => integer()();
  TextColumn get title => text().nullable()();
  TextColumn get posterPath => text().nullable()();
  TextColumn get backdropPath => text().nullable()();
  TextColumn get overview => text().nullable()();
  TextColumn get releaseDate => text().nullable()();
  RealColumn get voteAverage => real().nullable()();
  IntColumn get voteCount => integer().nullable()();
  BoolColumn get bookmarked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [CachedMovies])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  @override
  int get schemaVersion => 1;

  Future<void> upsertMovies(List<CachedMoviesCompanion> items) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(cachedMovies, items);
    });
  }

  Stream<List<CachedMovie>> watchAllMovies() => select(cachedMovies).watch();

  Future<List<CachedMovie>> getAllMovies() => select(cachedMovies).get();

  Future<void> updateBookmark(int id, bool bookmarked) async {
    await (update(cachedMovies)..where((tbl) => tbl.id.equals(id))).write(CachedMoviesCompanion(
      bookmarked: Value(bookmarked),
    ));
  }

  Future<CachedMovie?> getMovieById(int id) => (select(cachedMovies)..where((t) => t.id.equals(id))).getSingleOrNull();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'movies.sqlite'));
    return NativeDatabase(file);
  });
}
