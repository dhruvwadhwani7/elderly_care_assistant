import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final logger = Logger();

  Future<UserCredential> signUp(String email, String password) {
    logger.i("User Signed Up");
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> signIn(String email, String password) {
    logger.i("User Logged In");
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() {
    logger.i("User Signed Out");
    return _auth.signOut();
  }

  Stream<User?> authStateChanges() => _auth.authStateChanges();
}
