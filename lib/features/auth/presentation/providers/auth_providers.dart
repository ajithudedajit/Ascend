import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/auth/firebase_auth_service.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Composition root binding. Swap the implementation here to change backends.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthService(),
);

/// Single source of truth for auth state across the whole app.
final authStateProvider = StreamProvider<AuthUser>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);
