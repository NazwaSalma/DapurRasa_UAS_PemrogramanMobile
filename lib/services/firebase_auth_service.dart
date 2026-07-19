
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream untuk mendengarkan perubahan status login
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Mendapatkan user yang sedang login saat ini
  User? get currentUser => _auth.currentUser;

  // Login menggunakan Email dan Password
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('Tidak ada akun yang ditemukan untuk email tersebut.');
      } else if (e.code == 'wrong-password') {
        throw Exception('Password salah untuk email tersebut.');
      } else if (e.code == 'invalid-credential') {
        throw Exception('Email atau password salah.');
      }
      throw Exception(e.message ?? 'Terjadi kesalahan saat login.');
    } catch (e) {
      throw Exception('Terjadi kesalahan yang tidak terduga.');
    }
  }

  // Register akun baru menggunakan Email dan Password
  Future<User?> createUserWithEmailAndPassword(String email, String password, String name) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update profil dengan nama pengguna
      await credential.user?.updateDisplayName(name);
      // Reload agar displayName langsung terbaca
      await credential.user?.reload();
      
      return _auth.currentUser;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('Password terlalu lemah. Gunakan minimal 6 karakter.');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('Akun sudah ada untuk email tersebut.');
      } else if (e.code == 'invalid-email') {
        throw Exception('Format email tidak valid.');
      }
      throw Exception(e.message ?? 'Terjadi kesalahan saat mendaftar.');
    } catch (e) {
      throw Exception('Terjadi kesalahan yang tidak terduga.');
    }
  }

  // Kirim email reset password (Magic Link)
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      // Setup ActionCodeSettings to ensure the link opens the app if installed or web
      await _auth.sendPasswordResetEmail(
        email: email,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-email') {
        throw Exception('Format email tidak valid.');
      } else if (e.code == 'user-not-found') {
        throw Exception('Tidak ada akun yang terdaftar dengan email ini.');
      }
      throw Exception(e.message ?? 'Terjadi kesalahan saat mengirim link reset sandi.');
    } catch (e) {
      throw Exception('Terjadi kesalahan yang tidak terduga.');
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
