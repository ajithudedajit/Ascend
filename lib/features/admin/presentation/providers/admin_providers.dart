import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/functions/functions_admin_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/repositories/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => FunctionsAdminService(),
);

/// True when the signed-in user's role claim grants admin access.
/// UX gate only; server-side functions enforce the real authorization.
final isAdminProvider = Provider<bool>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  return auth != null && (auth.role == 'admin' || auth.role == 'superadmin');
});

class CreateContentController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> submit(String collection, Map<String, Object?> data) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(adminRepositoryProvider).createContent(collection, data),
    );
    return !state.hasError;
  }
}

final createContentControllerProvider =
    AsyncNotifierProvider<CreateContentController, void>(
  CreateContentController.new,
);
