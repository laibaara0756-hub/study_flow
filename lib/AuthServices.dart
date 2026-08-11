import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // 1. Email and Password Login
  Future<User?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Yeh exception throw karega taaki login screen par sahi error message show ho sake
      throw FirebaseAuthException(code: e.code, message: e.message);
    } catch (e) {
      throw Exception("Login failed: $e");
    }
  }

  // 2. Email and Password Sign Up / Registration
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw FirebaseAuthException(code: e.code, message: e.message);
    } catch (e) {
      throw Exception("Registration failed: $e");
    }
  }

  // 3. Google Sign-In
  Future<User?> signInWithGoogle() async {
    try {
      // Google sign in process trigger karein
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return null; // User ne sign-in cancel kar diya
      }

      // Authentication details lein
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // New credential banayein
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Firebase mein sign in karein
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      print("Google Sign-In Error: $e");
      return null;
    }
  }

  // 4. Sign Out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      print("Sign-Out Error: $e");
    }
  }

  // Current user stream (To check if user is logged in)
  Stream<User?> get user {
    return _auth.authStateChanges();
  }
}