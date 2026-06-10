import 'package:flutter/material.dart';

import '../../models/movie.dart';
import '../../services/auth_service.dart';
import '../../services/movie_service.dart';
import '../../widgets/movie_image.dart';
import '../about/about_screen.dart';
import '../api/api_movie_screen.dart';
import '../profile/profile_screen.dart';
import '../reviews/reviews_screen.dart';
import '../search/search_screen.dart';
import '../watchlists/watchlists_screen.dart';
import 'add_movie_screen.dart';
import 'favorites_screen.dart';
import 'movie_detail_screen.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  final _movieService = MovieService();
  final _authService = AuthService();
  bool _isGrid = false;

  Future<void> _confirmDelete(BuildContext context, Movie movie) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Excluir Filme',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Deseja excluir "${movie.title}" da sua lista?',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await _movieService.deleteMovie(movie.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${movie.title}" foi removido.'),
          backgroundColor: Colors.grey[800],
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel excluir o filme.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CineList',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          IconButton(
            tooltip: 'Pesquisar',
            icon: const Icon(Icons.search),
            onPressed: () => _open(context, const SearchScreen()),
          ),
          IconButton(
            tooltip: _isGrid ? 'Ver lista' : 'Ver grade',
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
          PopupMenuButton<String>(
            color: const Color(0xFF1E1E1E),
            onSelected: (value) {
              switch (value) {
                case 'favorites':
                  _open(context, const FavoritesScreen());
                  break;
                case 'api':
                  _open(context, const ApiMovieScreen());
                  break;
                case 'reviews':
                  _open(context, const ReviewsScreen());
                  break;
                case 'lists':
                  _open(context, const WatchlistsScreen());
                  break;
                case 'profile':
                  _open(context, const ProfileScreen());
                  break;
                case 'about':
                  _open(context, const AboutScreen());
                  break;
                case 'logout':
                  _signOut();
                  break;
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'favorites',
                child: _MenuItem(
                  icon: Icons.favorite_outline,
                  label: 'Favoritos',
                ),
              ),
              PopupMenuItem(
                value: 'api',
                child: _MenuItem(
                  icon: Icons.cloud_download_outlined,
                  label: 'Buscar API',
                ),
              ),
              PopupMenuItem(
                value: 'reviews',
                child: _MenuItem(
                  icon: Icons.rate_review_outlined,
                  label: 'Resenhas',
                ),
              ),
              PopupMenuItem(
                value: 'lists',
                child: _MenuItem(
                  icon: Icons.playlist_add_check,
                  label: 'Listas',
                ),
              ),
              PopupMenuItem(
                value: 'profile',
                child: _MenuItem(icon: Icons.person_outline, label: 'Perfil'),
              ),
              PopupMenuItem(
                value: 'about',
                child: _MenuItem(icon: Icons.info_outline, label: 'Sobre'),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: _MenuItem(
                  icon: Icons.logout,
                  label: 'Sair',
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<Movie>>(
        stream: _movieService.watchMovies(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _EmptyState(
              icon: Icons.error_outline,
              title: 'Erro ao carregar filmes.',
              subtitle: snapshot.error.toString(),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            );
          }

          final movies = snapshot.data ?? [];
          if (movies.isEmpty) {
            return const _EmptyState(
              icon: Icons.movie_creation_outlined,
              title: 'Nenhum filme na lista.',
              subtitle: 'Adicione seu primeiro filme pelo botao +.',
            );
          }

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: _isGrid
                  ? _buildGrid(context, movies)
                  : _buildList(context, movies),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE50914),
        foregroundColor: Colors.white,
        onPressed: () => _open(context, const AddMovieScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Movie> movies) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: movies.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, index) {
        final movie = movies[index];
        return _MovieListTile(
          movie: movie,
          onTap: () => _open(context, MovieDetailScreen(movieId: movie.id)),
          onDelete: () => _confirmDelete(context, movie),
        );
      },
    );
  }

  Widget _buildGrid(BuildContext context, List<Movie> movies) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: movies.length,
      itemBuilder: (ctx, index) {
        final movie = movies[index];
        return _MovieGridCard(
          movie: movie,
          onTap: () => _open(context, MovieDetailScreen(movieId: movie.id)),
          onDelete: () => _confirmDelete(context, movie),
        );
      },
    );
  }
}

class _MovieListTile extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _MovieListTile({
    required this.movie,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 60,
                height: 80,
                child: MovieImage(path: movie.posterUrl),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${movie.genre} · ${movie.year}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        movie.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (movie.isFavorite)
              const Icon(Icons.favorite, color: Color(0xFFE50914), size: 20),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.grey,
                size: 20,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _MovieGridCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _MovieGridCard({
    required this.movie,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: MovieImage(
                  path: movie.posterUrl,
                  width: double.infinity,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 12),
                          const SizedBox(width: 3),
                          Text(
                            movie.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: onDelete,
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.grey,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MenuItem({
    required this.icon,
    required this.label,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
