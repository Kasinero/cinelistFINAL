import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/watchlist.dart';

class WatchlistService {
  WatchlistService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _userId {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuario nao autenticado.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _watchlists =>
      _firestore.collection('listas');

  Stream<List<Watchlist>> watchLists() {
    return _watchlists.where('userId', isEqualTo: _userId).snapshots().map((
      snapshot,
    ) {
      final lists = snapshot.docs.map(Watchlist.fromFirestore).toList();
      lists.sort((a, b) => a.priority.compareTo(b.priority));
      return lists;
    });
  }

  Future<void> addList({
    required String name,
    required String description,
    required String category,
    required int priority,
    required bool isPublic,
  }) {
    return _watchlists.add({
      'userId': _userId,
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'description': description.trim(),
      'category': category,
      'priority': priority,
      'isPublic': isPublic,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteList(String id) => _watchlists.doc(id).delete();
}
