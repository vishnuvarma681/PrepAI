import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'firestore_service.dart';

/// An error with a message that is safe to show directly to the user.
class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Wraps Firebase Authentication. Sessions persist automatically: Firebase
/// restores the signed-in user the next time the app starts.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AuthException('Registration failed. Please try again.');
      }
      await user.updateDisplayName(name.trim());
      await _tryEnsureProfile(user, name: name.trim());
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<User> signIn({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AuthException('Sign in failed. Please try again.');
      }
      await _tryEnsureProfile(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  /// Updates the name in both Firebase Auth and the Firestore profile.
  Future<void> updateProfileName(String name) async {
    final user = _auth.currentUser;
    if (user == null) throw AuthException('You are not signed in.');
    try {
      await user.updateDisplayName(name.trim());
      await FirestoreService.instance.updateName(user.uid, name);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    } on FirebaseException {
      throw AuthException('Could not save your name. Please try again.');
    }
  }

  /// Returns a fresh Firebase ID token. The Flutter app sends it to the Azure
  /// backend as `Authorization: Bearer <token>` (used from Phase 4).
  Future<String> getIdToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) throw AuthException('You are not signed in.');
    try {
      final token = await user.getIdToken(forceRefresh);
      if (token == null || token.isEmpty) {
        throw AuthException('Could not get a session token. Sign in again.');
      }
      return token;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  /// Profile creation must not block login if Firestore is briefly
  /// unavailable. The home screen retries it.
  Future<void> _tryEnsureProfile(User user, {String? name}) async {
    try {
      await FirestoreService.instance.ensureUserProfile(user, name: name);
    } catch (e) {
      debugPrint('Could not create user profile yet: $e');
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase.';
      case 'requires-recent-login':
        return 'Please sign in again to continue.';
      default:
        return 'Something went wrong ($code). Please try again.';
    }
  }
}
