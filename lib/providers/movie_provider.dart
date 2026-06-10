import 'package:flutter/material.dart';

import '../models/movie.dart';

class MovieProvider extends ChangeNotifier {
  final List<Movie> _movies = [];

  List<Movie> get movies => List.unmodifiable(_movies);

  List<Movie> get favoriteMovies =>
      _movies.where((movie) => movie.isFavorite).toList();

  void addMovie(Movie movie) {
    _movies.add(movie);
    notifyListeners();
  }

  void removeMovie(String id) {
    _movies.removeWhere((movie) => movie.id == id);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _movies.indexWhere((movie) => movie.id == id);
    if (index == -1) return;
    _movies[index].isFavorite = !_movies[index].isFavorite;
    notifyListeners();
  }

  Movie? getMovieById(String id) {
    for (final movie in _movies) {
      if (movie.id == id) return movie;
    }
    return null;
  }
}
