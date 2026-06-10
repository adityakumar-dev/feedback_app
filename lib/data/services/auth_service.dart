import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract class AuthService {
  Future<bool> signInWithGoogle();
  Future<void> signOut();
}

class AuthServiceImpl implements AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  @override
  Future<bool> signInWithGoogle() async {
    await _googleSignIn.initialize();
    final GoogleSignInAccount? googleUser = await _googleSignIn.authenticate();
    debugPrint("googleuser: ${googleUser}");
    debugPrint("googleuser: ${googleUser?.email}");
    if (googleUser == null) {
      return false; // User cancelled
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential = await _auth.signInWithCredential(
      credential,
    );
    return userCredential.user != null;
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
