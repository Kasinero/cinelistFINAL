import 'package:cloud_firestore/cloud_firestore.dart';

class Movie {
  final String id;
  final String userId;
  final String title;
  final String genre;
  final int year;
  final String synopsis;
  final double rating;
  final String posterUrl;
  final String backdropUrl;
  final String source;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  bool isFavorite;

  Movie({
    required this.id,
    required this.userId,
    required this.title,
    required this.genre,
    required this.year,
    required this.synopsis,
    required this.rating,
    required this.posterUrl,
    required this.backdropUrl,
    this.source = 'manual',
    this.createdAt,
    this.updatedAt,
    this.isFavorite = false,
  });

  factory Movie.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return Movie(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      genre: data['genre'] as String? ?? '',
      year: (data['year'] as num?)?.toInt() ?? 0,
      synopsis: data['synopsis'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      posterUrl: data['posterUrl'] as String? ?? '',
      backdropUrl: data['backdropUrl'] as String? ?? '',
      source: data['source'] as String? ?? 'manual',
      createdAt: _dateFromTimestamp(data['createdAt']),
      updatedAt: _dateFromTimestamp(data['updatedAt']),
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'titleLower': title.toLowerCase(),
      'genre': genre,
      'genreLower': genre.toLowerCase(),
      'year': year,
      'synopsis': synopsis,
      'rating': rating,
      'posterUrl': posterUrl,
      'backdropUrl': backdropUrl,
      'isFavorite': isFavorite,
      'source': source,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _dateFromTimestamp(Object? value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }

  Movie copyWith({
    String? id,
    String? userId,
    String? title,
    String? genre,
    int? year,
    String? synopsis,
    double? rating,
    String? posterUrl,
    String? backdropUrl,
    String? source,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
  }) {
    return Movie(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      synopsis: synopsis ?? this.synopsis,
      rating: rating ?? this.rating,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
