import '../entities/auth_user.dart';

/// Abstract auth contract. Implemented in the data/services layer so the
/// backend can be swapped without touching domain or presentation.
abstract interface class AuthRepository {
  /// Single source of truth for auth state across the app.
  Stream<AuthUser> authStateChanges();

  Future<AuthUser> signInWithGoogle();

  Future<void> signOut();

  /// Force-refresh the ID token so updated custom claims take effect.
  Future<void> reloadClaims();

  AuthUser get currentUser;
}
