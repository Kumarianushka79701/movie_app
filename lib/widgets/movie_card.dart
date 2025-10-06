import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/movie.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final Widget? trailing;

  const MovieCard(
      {required this.movie, required this.onTap, this.trailing, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: movie.posterPath.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: 'https://image.tmdb.org/t/p/w200${movie.posterPath}',
              width: 50,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  const Icon(Icons.image, color: Colors.grey),
              errorWidget: (context, url, error) => Image.asset(
                  'assets/images/placeholder.png',
                  width: 50,
                  fit: BoxFit.cover),
            )
          : Image.asset('assets/images/placeholder.png',
              width: 50, fit: BoxFit.cover),
      title: Text(movie.title),
      subtitle: Text(movie.releaseDate),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
