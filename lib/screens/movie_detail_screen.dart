import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../services/db_service.dart';
import '../services/api_service.dart';
import '../models/movie.dart';
import 'package:share_plus/share_plus.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;
  const MovieDetailScreen({Key? key, required this.movieId}) : super(key: key);

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  Movie? movie;
  bool loading = true;
  bool bookmarked = false;
  String localPosterPath = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Download and save image locally
  Future<String> downloadImage(String url, int movieId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/poster_$movieId.jpg');

      if (!file.existsSync()) {
        final response = await Dio().get<List<int>>(
          url,
          options: Options(responseType: ResponseType.bytes),
        );
        await file.writeAsBytes(response.data!);
      }

      return file.path;
    } catch (e) {
      return '';
    }
  }

  Future<void> _load() async {
    final api = ApiService();
    final db = DBService();

    try {
      // Try fetching online
      final m = await api.fetchDetails(widget.movieId);
      final isB = await db.isBookmarked(widget.movieId);

      // Download image locally
      String path = '';
      if (m.posterPath.isNotEmpty) {
        path = await downloadImage(
            'https://image.tmdb.org/t/p/w500${m.posterPath}', m.id);
      }

      // Cache movie for offline use
      await db.cacheMovies([m]);

      setState(() {
        movie = m;
        bookmarked = isB;
        localPosterPath = path;
        loading = false;
      });
    } catch (e) {
      // Offline: load cached movie
      final cachedMovies = await db.getCachedMovies();
      Movie? offlineMovie;

      for (var m in cachedMovies) {
        if (m.id == widget.movieId) {
          offlineMovie = m;
          break;
        }
      }

      if (offlineMovie != null) {
        final isB = await db.isBookmarked(widget.movieId);

        // Load local image if exists
        String path = '';
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/poster_${offlineMovie.id}.jpg');
        if (file.existsSync()) path = file.path;

        setState(() {
          movie = offlineMovie;
          bookmarked = isB;
          localPosterPath = path;
          loading = false;
        });
      } else {
        // No offline data
        setState(() {
          loading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Movie details not available offline'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = DBService();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        foregroundColor: Colors.white,
        backgroundColor: Colors.blueAccent,
        title: Text(movie?.title ?? 'Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              final link = 'myapp://movie/${widget.movieId}';
              Share.share('Check this movie: $link');
            },
          )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Poster image
                  if (localPosterPath.isNotEmpty)
                    Image.file(
                      File(localPosterPath),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 300,
                    )
                  else if (movie?.posterPath != null &&
                      movie!.posterPath.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl:
                          'https://image.tmdb.org/t/p/w500${movie!.posterPath}',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 300,
                      placeholder: (context, url) => Image.asset(
                          'assets/images/placeholder.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 300),
                      errorWidget: (context, url, error) => Image.asset(
                          'assets/images/placeholder.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 300),
                    )
                  else
                    Image.asset(
                      'assets/images/placeholder.png',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 300,
                    ),

                  // Title
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      movie?.title ?? '',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),

                  // Release date & rating
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text(
                      'Release: ${movie?.releaseDate ?? 'N/A'} • Rating: ${movie?.voteAverage ?? 'N/A'}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),

                  // Overview
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(movie?.overview ?? ''),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        child: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
        onPressed: () async {
          if (movie == null) return;
          if (bookmarked) {
            await db.removeBookmark(movie!.id);
          } else {
            await db.addBookmark(movie!);
          }
          setState(() {
            bookmarked = !bookmarked;
          });
        },
      ),
    );
  }
}
