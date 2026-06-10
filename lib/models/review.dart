import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String userId;
  final String movieTitle;
  final String text;
  final double rating;
  final String mood;
  final bool watchedInCinema;
  final DateTime? createdAt;

  const Review({
    required this.id,
    required this.userId,
    required this.movieTitle,
    required this.text,
    required this.rating,
    required this.mood,
    required this.watchedInCinema,
    this.createdAt,
  });

  factory Review.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return Review(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      movieTitle: data['movieTitle'] as String? ?? '',
      text: data['text'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      mood: data['mood'] as String? ?? '',
      watchedInCinema: data['watchedInCinema'] as bool? ?? false,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
