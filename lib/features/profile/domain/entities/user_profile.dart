import '../../../onboarding/domain/entities/student_profile.dart';

/// The authenticated user's profile. Pure domain, no framework imports.
class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final Year? year;
  final Branch? branch;
  final String? photoUrl;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.year,
    this.branch,
    this.photoUrl,
  });

  /// Only the user-mutable fields. `role`, `email`, and `uid` are intentionally
  /// excluded so they can never be changed by a client write.
  Map<String, Object?> toUpdate() => {
        'displayName': displayName.trim(),
        if (year != null) 'year': year!.value,
        if (branch != null) 'branch': branch!.value,
      };
}
