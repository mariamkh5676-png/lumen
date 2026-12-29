import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.messageKey);
  final String messageKey;
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
    );
  }

  Future<void> login(String email, String password) {
    return _guard(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    });
  }

  Future<void> register(String name, String email, String password) {
    return _guard(() async {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = result.user!;
      await user.updateDisplayName(name.trim());
      await user.reload();
      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> sendResetLink(String email) {
    return _guard(() async {
      try {
        await _auth.sendPasswordResetEmail(email: email.trim());
      } on FirebaseAuthException catch (e) {
        if (e.code != 'user-not-found') rethrow;
      }
    });
  }

  Future<void> updateName(String name) {
    return _guard(() async {
      final user = _auth.currentUser!;
      await user.updateDisplayName(name.trim());
      await user.reload();
      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> logout() => _auth.signOut();

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'errLogin',
        'invalid-email' => 'errEmail',
        'email-already-in-use' => 'errEmailUsed',
        'weak-password' => 'errPassword',
        'network-request-failed' => 'errNetwork',
        'too-many-requests' => 'errTooMany',
        _ => 'errUnknown',
      });
    } on FirebaseException {
      throw const AuthFailure('errUnknown');
    }
  }
}

final authService = AuthService();