import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/movie_viewmodel.dart';
import '../widgets/movie_card.dart';
import '../utils/debounce.dart';
import '../services/db_service.dart';
import 'movie_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final Debouncer _debouncer = Debouncer(milliseconds: 700);
  List results = [];
  bool loading = false;
  bool offlineFallback = false; // To know if offline DB is used

  @override
  void dispose() {
    _controller.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debouncer.run(() async {
      if (q.trim().isEmpty) {
        setState(() {
          results = [];
          offlineFallback = false;
        });
        return;
      }

      setState(() {
        loading = true;
        offlineFallback = false;
      });

      final vm = Provider.of<MovieViewModel>(context, listen: false);
      final db = DBService();

      List r = [];
      try {
        // Try online search first
        r = await vm.search(q);
      } catch (_) {
        // Fallback to offline search if API fails
        r = await db.searchMoviesOffline(q);
        offlineFallback = true;
      }

      setState(() {
        results = r;
        loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
        title: const Text('Search Movies'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: 'Search...'),
              onChanged: _onChanged,
            ),
          ),
          if (loading) const LinearProgressIndicator(),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: offlineFallback
                        ? const Text(
                            'No movies found offline',
                            style: TextStyle(fontSize: 16),
                          )
                        : const Text(
                            'No movies found',
                            style: TextStyle(fontSize: 16),
                          ),
                  )
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final m = results[index];
                      return MovieCard(
                        movie: m,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieDetailScreen(movieId: m.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
