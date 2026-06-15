import '../entities/user_profile.dart';

/// Contract for reading and updating the signed-in user's own profile.
abstract interface class ProfileRepository {
  Stream<UserProfile?> watchProfile();
  Future<void> updateProfile(UserProfile profile);
}
