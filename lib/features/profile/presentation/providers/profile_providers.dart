import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/firestore/firestore_profile_service.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirestoreProfileService(),
);

/// Stream of the signed-in user's profile.
final profileProvider = StreamProvider<UserProfile?>(
  (ref) => ref.watch(profileRepositoryProvider).watchProfile(),
);

/// Edit submission state.
class ProfileEditController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> save(UserProfile profile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(profileRepositoryProvider).updateProfile(profile),
    );
    return !state.hasError;
  }
}

final profileEditControllerProvider =
    AsyncNotifierProvider<ProfileEditController, void>(ProfileEditController.new);
