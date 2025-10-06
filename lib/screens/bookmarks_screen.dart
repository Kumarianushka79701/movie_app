import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/movie_viewmodel.dart';
import 'movie_detail_screen.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<MovieViewModel>(context);
    final bookmarks = vm.bookmarks;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        foregroundColor: Colors.white,
        backgroundColor: Colors.blueAccent,
        title: const Text('Bookmarks'),
      ),
      body: bookmarks.isEmpty
          ? const Center(child: Text('No bookmarks yet'))
          : ListView.builder(
              itemCount: bookmarks.length,
              itemBuilder: (context, index) {
                final m = bookmarks[index];
                return ListTile(
                  leading: m.posterPath.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl:
                              'https://image.tmdb.org/t/p/w200${m.posterPath}',
                          placeholder: (context, url) => Image.asset(
                              'assets/images/placeholder.png',
                              fit: BoxFit.cover),
                          errorWidget: (context, url, error) => Image.asset(
                              'assets/images/placeholder.png',
                              fit: BoxFit.cover),
                          width: 50,
                          fit: BoxFit.cover,
                        )
                      : Image.asset('assets/images/placeholder.png', width: 50),
                  title: Text(m.title),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MovieDetailScreen(movieId: m.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
