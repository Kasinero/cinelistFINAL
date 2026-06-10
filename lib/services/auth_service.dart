import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String registrationCode,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-created',
        message: 'Nao foi possivel criar o usuario.',
      );
    }

    await user.updateDisplayName(name.trim());

    await _firestore.collection('usuarios').doc(user.uid).set({
      'userId': user.uid,
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'email': email.trim(),
      'phone': phone.trim(),
      'registrationCode': registrationCode.trim(),
      'role': 'aluno',
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String registrationCode,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuario nao autenticado.');

    await user.updateDisplayName(name.trim());

    await _firestore.collection('usuarios').doc(user.uid).set({
      'userId': user.uid,
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'email': user.email ?? '',
      'phone': phone.trim(),
      'registrationCode': registrationCode.trim(),
      'role': 'aluno',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> profileStream() {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuario nao autenticado.');

    return _firestore.collection('usuarios').doc(user.uid).snapshots();
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();
}
