import '../entities/student_profile.dart';

/// Contract for completing onboarding. Implemented against a Cloud Function
/// so the profile write and the onboarding claim flip happen atomically and
/// server-validated. The client never marks itself onboarded directly.
abstract interface class OnboardingRepository {
  Future<void> completeOnboarding(StudentProfile profile);
}
