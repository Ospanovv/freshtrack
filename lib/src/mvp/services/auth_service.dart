import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    String? googleClientId,
    String? googleServerClientId,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _googleClientId = googleClientId,
       _googleServerClientId = googleServerClientId;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final String? _googleClientId;
  final String? _googleServerClientId;
  Future<void>? _googleInitializeFuture;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final UserCredential credential = await _firebaseAuth
        .createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );

    if (credential.user != null) {
      await credential.user!.updateDisplayName(displayName.trim());
      await credential.user!.sendEmailVerification();
      await credential.user!.reload();
    }

    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      return _firebaseAuth.signInWithPopup(GoogleAuthProvider());
    }

    await _ensureGoogleInitialized();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw FirebaseAuthException(
        code: 'google-auth-unsupported',
        message: 'Google sign-in is not supported on this platform.',
      );
    }

    final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
    final GoogleSignInAuthentication auth = googleUser.authentication;

    if (auth.idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-google-id-token',
        message: 'Google did not return an ID token.',
      );
    }

    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: auth.idToken,
    );

    return _firebaseAuth.signInWithCredential(credential);
  }

  Future<void> sendEmailVerification() async {
    final User? user = _firebaseAuth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> reloadCurrentUser() async {
    await _firebaseAuth.currentUser?.reload();
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();

    if (kIsWeb) {
      return;
    }

    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Firebase sign-out has already completed; ignore Google local sign-out issues.
    }
  }

  Future<void> _ensureGoogleInitialized() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final String? serverClientId = _googleServerClientId?.trim();
      if (serverClientId == null || serverClientId.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-google-server-client-id',
          message:
              'Google sign-in on Android requires GOOGLE_SERVER_CLIENT_ID (Web client ID).',
        );
      }
    }

    _googleInitializeFuture ??= _googleSignIn.initialize(
      clientId: _googleClientId,
      serverClientId: _googleServerClientId,
    );
    return _googleInitializeFuture!;
  }
}
