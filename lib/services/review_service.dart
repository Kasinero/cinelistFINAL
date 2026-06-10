import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/review.dart';

class ReviewService {
  ReviewService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _userId {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuario nao autenticado.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection('resenhas');

  Stream<List<Review>> watchReviews() {
    return _reviews.where('userId', isEqualTo: _userId).snapshots().map((
      snapshot,
    ) {
      final reviews = snapshot.docs.map(Review.fromFirestore).toList();
      reviews.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      return reviews;
    });
  }

  Future<void> addReview({
    required String movieTitle,
    required String text,
    required double rating,
    required String mood,
    required bool watchedInCinema,
  }) {
    return _reviews.add({
      'userId': _userId,
      'movieTitle': movieTitle.trim(),
      'movieTitleLower': movieTitle.trim().toLowerCase(),
      'text': text.trim(),
      'rating': rating,
      'mood': mood,
      'watchedInCinema': watchedInCinema,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteReview(String id) => _reviews.doc(id).delete();
}
