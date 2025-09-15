import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/core/constant.dart';
import 'package:untitled/domain/entities/movie_entity.dart';

class MovieCard extends StatelessWidget {
  final MovieEntity movie;
  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final poster = movie.posterPath != null
        ? '${Constants.tmdbImageBase}/w300${movie.posterPath}'
        : null;

    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          poster != null
              ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: poster,
              height: 200,
              width: 140,
              fit: BoxFit.cover,
            ),
          )
              : Container(
            height: 200,
            width: 140,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 5),
          Text(
            movie.title.isNotEmpty ? movie.title : "Untitled",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:  GoogleFonts.montserrat(fontSize: 12,fontWeight: FontWeight.w400),
          ),
          if (movie.releaseDate != null && movie.releaseDate!.isNotEmpty)
            Text(
              movie.releaseDate!,
              style:  GoogleFonts.montserrat(fontSize: 10,fontWeight: FontWeight.w400),
            ),
        ],
      ),
    );
  }
}
