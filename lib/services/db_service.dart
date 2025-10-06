import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  factory DBService() => _instance;
  DBService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'movies_app.db');
    return await openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE bookmarks(
          id INTEGER PRIMARY KEY,
          title TEXT,
          posterPath TEXT,
          overview TEXT,
          releaseDate TEXT,
          voteAverage REAL
        )
      ''');
      await db.execute('''
        CREATE TABLE cached_movies(
          id INTEGER PRIMARY KEY,
          title TEXT,
          posterPath TEXT,
          overview TEXT,
          releaseDate TEXT,
          voteAverage REAL
        )
      ''');
    });
  }

  Future<void> addBookmark(Movie movie) async {
    final db = await database;
    await db.insert('bookmarks', movie.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeBookmark(int id) async {
    final db = await database;
    await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Movie>> getBookmarks() async {
    final db = await database;
    final res = await db.query('bookmarks');
    return res.map((e) => Movie.fromMap(e)).toList();
  }

  Future<void> cacheMovies(List<Movie> movies) async {
    final db = await database;
    final batch = db.batch();
    for (final m in movies) {
      batch.insert('cached_movies', m.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Movie>> getCachedMovies() async {
    final db = await database;
    final res = await db.query('cached_movies');
    return res.map((e) => Movie.fromMap(e)).toList();
  }

  Future<bool> isBookmarked(int id) async {
    final db = await database;
    final res = await db.query('bookmarks', where: 'id = ?', whereArgs: [id]);
    return res.isNotEmpty;
  }

  // Add this inside DBService
  Future<List<Movie>> searchMoviesOffline(String query) async {
    final db = await database;
    final res = await db.query(
      'cached_movies',
      where: 'title LIKE ?',
      whereArgs: ['%$query%'],
    );
    return res.map((e) => Movie.fromMap(e)).toList();
  }
}
