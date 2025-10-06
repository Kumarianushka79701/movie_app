import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  // TODO: replace with your TMDB API key
  static const String apiKey = '69730f17f3e9566ec9eac432e339d22f';

  Future<List<Movie>> fetchTrending() async {
    final url = Uri.parse('$_baseUrl/trending/movie/day?api_key=$apiKey');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List results = data['results'] ?? [];
      return results.map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load trending');
    }
  }

  Future<List<Movie>> fetchNowPlaying() async {
    final url = Uri.parse('$_baseUrl/movie/now_playing?api_key=$apiKey');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List results = data['results'] ?? [];
      return results.map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load now playing');
    }
  }

  Future<List<Movie>> searchMovies(String query) async {
    final url = Uri.parse(
        '$_baseUrl/search/movie?api_key=$apiKey&query=${Uri.encodeQueryComponent(query)}');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List results = data['results'] ?? [];
      return results.map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Failed to search movies');
    }
  }

  Future<Movie> fetchDetails(int id) async {
    final url = Uri.parse('$_baseUrl/movie/$id?api_key=$apiKey');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return Movie.fromJson(data);
    } else {
      throw Exception('Failed to fetch details');
    }
  }
}
