import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/functions/functions_onboarding_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/student_profile.dart';
import '../../domain/repositories/onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => FunctionsOnboardingService(
    auth: ref.watch(authRepositoryProvider),
  ),
);

/// Submission state for the onboarding form.
class OnboardingController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> submit(StudentProfile profile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(onboardingRepositoryProvider).completeOnboarding(profile),
    );
    return !state.hasError;
  }
}

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, void>(OnboardingController.new);
