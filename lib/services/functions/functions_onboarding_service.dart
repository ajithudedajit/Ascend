import 'package:cloud_functions/cloud_functions.dart';

import '../../core/error/exceptions.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/onboarding/domain/entities/student_profile.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../logging/secure_logger.dart';

/// Calls the `completeOnboarding` callable, then force-refreshes the ID token
/// so the updated `onboarding` custom claim takes effect on the client.
class FunctionsOnboardingService implements OnboardingRepository {
  FunctionsOnboardingService({
    required AuthRepository auth,
    FirebaseFunctions? functions,
    SecureLogger log = const SecureLogger(),
  })  : _auth = auth,
        _functions = functions ?? FirebaseFunctions.instance,
        _log = log;

  final AuthRepository _auth;
  final FirebaseFunctions _functions;
  final SecureLogger _log;

  @override
  Future<void> completeOnboarding(StudentProfile profile) async {
    try {
      final callable = _functions.httpsCallable('completeOnboarding');
      await callable.call<Map<String, dynamic>>(profile.toPayload());
      await _auth.reloadClaims(); // refresh token so onboarding:true applies
      _log.event('onboarding.complete');
    } on FirebaseFunctionsException catch (e) {
      _log.error('onboarding.failed', e);
      throw ServerException(e.message ?? 'Onboarding failed');
    }
  }
}
