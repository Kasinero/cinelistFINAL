import 'package:flutter/material.dart';

import '../../models/movie.dart';
import '../../services/movie_service.dart';
import '../../widgets/movie_image.dart';
import '../movies/movie_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  final _movieService = MovieService();
  String _orderBy = 'title';
  bool _descending = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisar Filmes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _queryController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Pesquisar por titulo',
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'title', label: Text('Titulo')),
                          ButtonSegment(value: 'year', label: Text('Ano')),
                          ButtonSegment(value: 'rating', label: Text('Nota')),
                        ],
                        selected: {_orderBy},
                        onSelectionChanged: (value) =>
                            setState(() => _orderBy = value.first),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Inverter ordem',
                      onPressed: () =>
                          setState(() => _descending = !_descending),
                      icon: Icon(
                        _descending ? Icons.arrow_downward : Icons.arrow_upward,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: StreamBuilder<List<Movie>>(
                    stream: _movieService.searchMovies(
                      term: _queryController.text,
                      orderBy: _orderBy,
                      descending: _descending,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE50914),
                          ),
                        );
                      }

                      final movies = snapshot.data ?? [];
                      if (movies.isEmpty) {
                        return const Center(
                          child: Text(
                            'Nenhum resultado encontrado.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        );
                      }

                      return ListView.separated(
                        itemCount: movies.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final movie = movies[index];
                          return ListTile(
                            tileColor: const Color(0xFF1E1E1E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: SizedBox(
                                width: 42,
                                height: 56,
                                child: MovieImage(path: movie.posterUrl),
                              ),
                            ),
                            title: Text(
                              movie.title,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              '${movie.genre} - ${movie.year}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            trailing: Text(
                              movie.rating.toStringAsFixed(1),
                              style: const TextStyle(color: Colors.amber),
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    MovieDetailScreen(movieId: movie.id),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
