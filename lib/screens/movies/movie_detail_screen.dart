import 'package:flutter/material.dart';

import '../../models/movie.dart';
import '../../services/movie_service.dart';
import '../../widgets/movie_image.dart';
import 'add_movie_screen.dart';

class MovieDetailScreen extends StatelessWidget {
  final String movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context) {
    final movieService = MovieService();

    return StreamBuilder<Movie?>(
      stream: movieService.watchMovie(movieId),
      builder: (context, snapshot) {
        final movie = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            ),
          );
        }

        if (movie == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalhes')),
            body: const Center(
              child: Text(
                'Filme nao encontrado.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalhes do Filme'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddMovieScreen(movie: movie),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Favoritar',
                icon: Icon(
                  movie.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: movie.isFavorite
                      ? const Color(0xFFE50914)
                      : Colors.grey,
                ),
                onPressed: () => _toggleFavorite(context, movieService, movie),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: MovieImage(
                    path: movie.backdropUrl.isEmpty
                        ? movie.posterUrl
                        : movie.backdropUrl,
                    width: double.infinity,
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (movie.isFavorite)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE50914),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.favorite,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Favorito',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Text(
                            movie.title,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _Chip(
                                label: movie.genre,
                                icon: Icons.category_outlined,
                              ),
                              _Chip(
                                label: movie.year.toString(),
                                icon: Icons.calendar_today_outlined,
                              ),
                              _Chip(
                                label: movie.rating.toStringAsFixed(1),
                                icon: Icons.star,
                                color: Colors.amber,
                              ),
                              _Chip(
                                label: movie.source == 'manual'
                                    ? 'Manual'
                                    : 'API publica',
                                icon: Icons.cloud_outlined,
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          const Text(
                            'Sinopse',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            movie.synopsis,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _toggleFavorite(context, movieService, movie),
                              icon: Icon(
                                movie.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                              ),
                              label: Text(
                                movie.isFavorite
                                    ? 'Remover dos Favoritos'
                                    : 'Adicionar aos Favoritos',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: movie.isFavorite
                                    ? Colors.grey[800]
                                    : const Color(0xFFE50914),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    MovieService service,
    Movie movie,
  ) async {
    try {
      await service.toggleFavorite(movie);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            movie.isFavorite
                ? 'Removido dos favoritos.'
                : 'Adicionado aos favoritos.',
          ),
          backgroundColor: movie.isFavorite
              ? Colors.grey[800]
              : const Color(0xFFE50914),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel atualizar favorito.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? color;

  const _Chip({required this.label, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color ?? Colors.grey),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: color ?? Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
