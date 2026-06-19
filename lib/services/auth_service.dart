import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:developer' as developer;
import 'api_service.dart';

class AuthService {
  static final _googleSignIn = GoogleSignIn();
  static final _auth = FirebaseAuth.instance;

  static Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return null;

      final googleAuth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);

      final idToken = googleAuth.idToken;
      if (idToken == null) return null;

      final result = await ApiService.loginGoogle(idToken);
      if (result["access_token"] != null) {
        await ApiService.saveToken(result["access_token"]);
      }
      return result;
    } catch (e) {
      developer.log("Google Sign-In error: $e");
      return {"error": e.toString()};
    }
  }

  static Future<void> signOut() async {
    try { await _googleSignIn.signOut(); } catch (_) {}
    try { await _auth.signOut(); } catch (_) {}
    await ApiService.clearToken();
  }
}
