/// Pure domain entity. No Firebase imports so the domain layer stays portable.
class AuthUser {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;

  /// Mirrored from custom claims for UX/routing only. NEVER trusted for authz;
  /// authorization is enforced server-side by rules and Cloud Functions.
  final String role;
  final bool onboardingComplete;

  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = false,
    this.role = 'student',
    this.onboardingComplete = false,
  });

  /// Sentinel representing no authenticated user.
  static const empty = AuthUser(uid: '', email: '');

  bool get isAuthenticated => uid.isNotEmpty;
}
