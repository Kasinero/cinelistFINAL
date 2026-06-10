import 'package:cloud_firestore/cloud_firestore.dart';

class Watchlist {
  final String id;
  final String userId;
  final String name;
  final String description;
  final String category;
  final int priority;
  final bool isPublic;
  final DateTime? createdAt;

  const Watchlist({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.category,
    required this.priority,
    required this.isPublic,
    this.createdAt,
  });

  factory Watchlist.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return Watchlist(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      priority: (data['priority'] as num?)?.toInt() ?? 1,
      isPublic: data['isPublic'] as bool? ?? false,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
