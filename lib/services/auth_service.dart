
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mengambil status pengguna yang sedang login.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Fungsi registrasi akun baru.
  Future<UserCredential> register(
    String email,
    String password,
  ) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Fungsi login.
  Future<UserCredential> login(
    String email,
    String password,
  ) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Fungsi logout.
  Future<void> logout() async {
    await _auth.signOut();
  }
}
