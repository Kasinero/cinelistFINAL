import 'package:flutter/material.dart';

import '../../models/movie.dart';
import '../../services/external_movie_service.dart';
import '../../services/movie_service.dart';
import '../../widgets/movie_image.dart';

class ApiMovieScreen extends StatefulWidget {
  const ApiMovieScreen({super.key});

  @override
  State<ApiMovieScreen> createState() => _ApiMovieScreenState();
}

class _ApiMovieScreenState extends State<ApiMovieScreen> {
  final _queryController = TextEditingController(text: 'Matrix');
  final _apiService = ExternalMovieService();
  final _movieService = MovieService();
  List<Movie> _results = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _isLoading = true);
    try {
      final results = await _apiService.search(_queryController.text);
      if (mounted) setState(() => _results = results);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel consumir a API publica.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _import(Movie movie) async {
    try {
      await _movieService.addMovie(movie);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${movie.title}" importado para sua lista.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel importar o filme.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Publica'),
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
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _queryController,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _search(),
                        decoration: const InputDecoration(
                          labelText: 'Buscar filme na iTunes Search API',
                          prefixIcon: Icon(
                            Icons.travel_explore,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _isLoading ? null : _search,
                      icon: const Icon(Icons.search),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE50914),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final movie = _results[index];
                            return ListTile(
                              tileColor: const Color(0xFF1E1E1E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: SizedBox(
                                  width: 48,
                                  height: 64,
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
                              trailing: IconButton(
                                tooltip: 'Importar',
                                onPressed: () => _import(movie),
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Color(0xFFE50914),
                                ),
                              ),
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
