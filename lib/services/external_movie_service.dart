import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/movie.dart';

class ExternalMovieService {
  Future<List<Movie>> search(String term) async {
    final cleanTerm = term.trim();
    if (cleanTerm.isEmpty) return [];

    final itunesResults = await _searchItunes(cleanTerm);
    if (itunesResults.isNotEmpty) return itunesResults;

    final tvMazeResults = await _searchTvMaze(cleanTerm);
    if (tvMazeResults.isNotEmpty) return tvMazeResults;

    throw Exception('Nao foi possivel consultar a API publica.');
  }

  Future<List<Movie>> _searchItunes(String cleanTerm) async {
    try {
      final uri = Uri.https('itunes.apple.com', '/search', {
        'term': cleanTerm,
        'media': 'movie',
        'entity': 'movie',
        'limit': '12',
        'country': 'BR',
      });

      final response = await http.get(uri);
      if (response.statusCode != 200) return [];

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final results = body['results'] as List<dynamic>? ?? [];

      return results.map((item) {
        final data = item as Map<String, dynamic>;
        final releaseDate = data['releaseDate'] as String? ?? '';
        final year = releaseDate.length >= 4
            ? int.tryParse(releaseDate.substring(0, 4)) ?? 0
            : 0;
        final poster = (data['artworkUrl100'] as String? ?? '').replaceAll(
          '100x100bb.jpg',
          '600x600bb.jpg',
        );

        return Movie(
          id: (data['trackId'] ?? DateTime.now().microsecondsSinceEpoch)
              .toString(),
          userId: '',
          title: data['trackName'] as String? ?? 'Filme sem titulo',
          genre: data['primaryGenreName'] as String? ?? 'Filme',
          year: year,
          synopsis:
              data['longDescription'] as String? ??
              data['shortDescription'] as String? ??
              'Sinopse nao informada pela API.',
          rating: 0,
          posterUrl: poster,
          backdropUrl: poster,
          source: 'itunes_api',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Movie>> _searchTvMaze(String cleanTerm) async {
    try {
      final uri = Uri.https('api.tvmaze.com', '/search/shows', {
        'q': cleanTerm,
      });

      final response = await http.get(uri);
      if (response.statusCode != 200) return [];

      final results = jsonDecode(response.body) as List<dynamic>;

      return results.take(12).map((item) {
        final data = item as Map<String, dynamic>;
        final show = data['show'] as Map<String, dynamic>? ?? {};
        final premiered = show['premiered'] as String? ?? '';
        final year = premiered.length >= 4
            ? int.tryParse(premiered.substring(0, 4)) ?? 0
            : 0;
        final image = show['image'] as Map<String, dynamic>? ?? {};
        final summary = _stripHtml(show['summary'] as String? ?? '');
        final genres = (show['genres'] as List<dynamic>? ?? [])
            .map((genre) => genre.toString())
            .join(' / ');
        final poster = image['original'] as String? ??
            image['medium'] as String? ??
            '';

        return Movie(
          id: (show['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
          userId: '',
          title: show['name'] as String? ?? 'Titulo sem nome',
          genre: genres.isEmpty ? 'Serie / TV' : genres,
          year: year,
          synopsis: summary.isEmpty
              ? 'Sinopse nao informada pela API.'
              : summary,
          rating: 0,
          posterUrl: poster,
          backdropUrl: poster,
          source: 'tvmaze_api',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  String _stripHtml(String input) {
    return input.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}
