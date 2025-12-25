import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  AuthService() {
    // Dengarkan perubahan auth Firebase
    _auth.authStateChanges().listen((user) {
      notifyListeners(); 
    });
  }

  // ======================
  // GETTERS (SOURCE OF TRUTH)
  // ======================

  User? get currentUser => _auth.currentUser;

  bool get isLoggedIn => currentUser != null;

  String? get displayName => currentUser?.displayName;

  String? get email => currentUser?.email;

  String? get photoURL => currentUser?.photoURL;

  // ======================
  // LOGIN EMAIL
  // ======================

  Future<void> loginWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e.code);
    }
  }

  // ======================
  // LOGIN GOOGLE
  // ======================

  Future<void> loginWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e.code);
    } catch (e) {
      throw 'Login Google gagal';
    }
  }

  // ======================
  // REGISTER
  // ======================

  Future<void> registerWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await userCredential.user?.updateDisplayName(displayName);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e.code);
    }
  }

  // ======================
  // LOGOUT
  // ======================

  Future<void> logout() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  // ======================
  // RESET PASSWORD
  // ======================

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e.code);
    }
  }

  // ======================
  // ERROR HANDLER
  // ======================

  String _handleFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Email tidak ditemukan';
      case 'wrong-password':
        return 'Password salah';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'weak-password':
        return 'Password terlalu lemah';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti';
      default:
        return 'Terjadi kesalahan ($code)';
    }
  }
}
