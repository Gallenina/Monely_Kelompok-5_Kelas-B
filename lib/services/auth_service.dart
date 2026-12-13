import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Inisialisasi Google Sign-In
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // Memantau status autentikasi
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Mengambil pengguna yang sedang login
  User? get currentUser => _auth.currentUser;

  // Registrasi email dan password
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Login email dan password
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Login menggunakan Google
  Future<UserCredential> signInWithGoogle() async {
    // Login Google untuk Web (Chrome)
    if (kIsWeb) {
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();

      googleProvider.setCustomParameters({'prompt': 'select_account'});

      return await _auth.signInWithPopup(googleProvider);
    }

    // Login Google untuk Android/iOS
    await _googleSignIn.initialize();

    final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await _auth.signInWithCredential(credential);
  }

  Future<UserCredential> linkEmailPassword({required String password}) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login dengan Google terlebih dahulu.');
    }

    final email = user.email;

    if (email == null) {
      throw Exception('Email akun Google tidak ditemukan.');
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    return await user.linkWithCredential(credential);
  }

  // Menghubungkan akun Google ke akun yang sedang login
  Future<UserCredential> linkGoogleAccount() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    // Menghubungkan Google untuk Web (Chrome)
    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();

      googleProvider.setCustomParameters({'prompt': 'select_account'});

      return await user.linkWithPopup(googleProvider);
    }

    // Menghubungkan Google untuk Android/iOS
    await _googleSignIn.initialize();

    final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await user.linkWithCredential(credential);
  }

  // Mengubah nama profil pengguna
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    if (name.trim().isEmpty) {
      throw Exception('Nama tidak boleh kosong.');
    }

    await user.updateDisplayName(name.trim());
    await user.reload();
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();

    // Logout Google hanya untuk Android/iOS
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
  }
}
