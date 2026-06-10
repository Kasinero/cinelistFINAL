import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/movie.dart';

class MovieService {
  MovieService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _movies =>
      _firestore.collection('filmes');

  String get _userId {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuario nao autenticado.');
    return user.uid;
  }

  Stream<List<Movie>> watchMovies() {
    return _movies.where('userId', isEqualTo: _userId).snapshots().map((
      snapshot,
    ) {
      final movies = snapshot.docs.map(Movie.fromFirestore).toList();
      movies.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      return movies;
    });
  }

  Stream<List<Movie>> watchFavorites() {
    return _movies
        .where('userId', isEqualTo: _userId)
        .where('isFavorite', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final movies = snapshot.docs.map(Movie.fromFirestore).toList();
          movies.sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
          );
          return movies;
        });
  }

  Stream<Movie?> watchMovie(String id) {
    return _movies.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      final movie = Movie.fromFirestore(doc);
      return movie.userId == _userId ? movie : null;
    });
  }

  Future<void> addMovie(Movie movie) async {
    await _movies.add({
      ...movie.copyWith(userId: _userId).toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateMovie(Movie movie) {
    return _movies
        .doc(movie.id)
        .update(movie.copyWith(userId: _userId).toFirestore());
  }

  Future<void> deleteMovie(String id) => _movies.doc(id).delete();

  Future<void> toggleFavorite(Movie movie) {
    return _movies.doc(movie.id).update({
      'isFavorite': !movie.isFavorite,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Movie>> searchMovies({
    required String term,
    required String orderBy,
    required bool descending,
  }) {
    final normalizedTerm = term.trim().toLowerCase();
    return _movies.where('userId', isEqualTo: _userId).snapshots().map((
      snapshot,
    ) {
      var movies = snapshot.docs.map(Movie.fromFirestore).toList();

      if (normalizedTerm.isNotEmpty) {
        movies = movies.where((movie) {
          final title = movie.title.toLowerCase();
          final genre = movie.genre.toLowerCase();
          return title.contains(normalizedTerm) || genre.contains(normalizedTerm);
        }).toList();
      }

      movies.sort((a, b) {
        final comparison = switch (orderBy) {
          'year' => a.year.compareTo(b.year),
          'rating' => a.rating.compareTo(b.rating),
          _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        };
        return descending ? -comparison : comparison;
      });
      return movies;
    });
  }
}
