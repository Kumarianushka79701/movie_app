import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import '../services/db_service.dart';

class MovieViewModel extends ChangeNotifier {
  final ApiService api;
  final DBService db;

  List<Movie> trending = [];
  List<Movie> nowPlaying = [];
  List<Movie> bookmarks = [];
  bool loading = false;

  MovieViewModel(this.api, this.db);

  Future<void> loadHome() async {
    loading = true;
    notifyListeners();
    try {
      final t = await api.fetchTrending();
      final n = await api.fetchNowPlaying();
      trending = t;
      nowPlaying = n;
      // cache to local DB
      await db.cacheMovies([...t, ...n]);
    } catch (e) {
      // fallback to cached
      final cached = await db.getCachedMovies();
      trending = cached;
      nowPlaying = cached;
    }
    bookmarks = await db.getBookmarks();
    loading = false;
    notifyListeners();
  }

  Future<void> refresh() async => await loadHome();

  Future<void> addBookmark(Movie m) async {
    await db.addBookmark(m);
    bookmarks = await db.getBookmarks();
    notifyListeners();
  }

  Future<void> removeBookmark(int id) async {
    await db.removeBookmark(id);
    bookmarks = await db.getBookmarks();
    notifyListeners();
  }

  Future<List<Movie>> search(String q) async {
    return await api.searchMovies(q);
  }

  Future<bool> isBookmarked(int id) async {
    return await db.isBookmarked(id);
  }
}
