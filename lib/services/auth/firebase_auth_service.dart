import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/error/exceptions.dart';
import '../../features/auth/domain/entities/auth_user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../logging/secure_logger.dart';

/// Firebase-backed implementation of [AuthRepository].
///
/// The client authenticates but never authorizes. Custom claims read here
/// are used only for routing/UX; every privileged action is re-verified
/// server-side by Security Rules and Cloud Functions.
class FirebaseAuthService implements AuthRepository {
  FirebaseAuthService({
    FirebaseAuth? auth,
    GoogleSignIn? google,
    SecureLogger log = const SecureLogger(),
  })  : _auth = auth ?? FirebaseAuth.instance,
        _google = google ?? GoogleSignIn(),
        _log = log;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final SecureLogger _log;

  @override
  Stream<AuthUser> authStateChanges() =>
      _auth.authStateChanges().asyncMap((user) async {
        if (user == null) return AuthUser.empty;
        return _mapUser(user);
      });

  @override
  AuthUser get currentUser {
    final user = _auth.currentUser;
    return user == null ? AuthUser.empty : AuthUser(uid: user.uid, email: user.email ?? '');
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    final googleUser = await _google.signIn();
    if (googleUser == null) throw const AuthCancelledException();

    final auth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    _log.event('auth.signin.success'); // no PII
    return _mapUser(result.user!);
  }

  @override
  Future<void> signOut() async {
    await _google.signOut(); // clear Google session, not just Firebase
    await _auth.signOut();
    _log.event('auth.signout');
  }

  @override
  Future<void> reloadClaims() async {
    await _auth.currentUser?.getIdToken(true); // force refresh after role change
  }

  Future<AuthUser> _mapUser(User user) async {
    // Claims come from the SIGNED token; the client cannot forge them.
    final token = await user.getIdTokenResult();
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      role: (token.claims?['role'] as String?) ?? 'student',
      onboardingComplete: (token.claims?['onboarding'] as bool?) ?? false,
    );
  }
}
