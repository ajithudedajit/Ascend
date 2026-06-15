import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/screens/admin_screen.dart';
import '../../features/admin/presentation/screens/create_content_screen.dart';
import '../../features/auth/domain/entities/auth_user.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/documents/presentation/screens/pdf_viewer_screen.dart';
import '../../features/home/presentation/screens/home_shell.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';

/// GoRouter with auth + onboarding redirect guards.
///
/// Guards are UX redirects only, NOT security. Real access control is
/// enforced server-side by Firestore rules and Cloud Functions.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final auth =
          ref.read(authStateProvider).valueOrNull ?? AuthUser.empty;
      final loggingIn = state.matchedLocation == '/login';
      final goingAdmin = state.matchedLocation.startsWith('/admin');

      if (!auth.isAuthenticated) return loggingIn ? null : '/login';
      if (!auth.onboardingComplete) return '/onboarding';
      // UX guard: non-admins are bounced from admin routes. Server enforces authz.
      if (goingAdmin && auth.role != 'admin' && auth.role != 'superadmin') {
        return '/home';
      }
      if (loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeShell(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminScreen(),
      ),
      GoRoute(
        path: '/admin/create',
        builder: (context, state) =>
            CreateContentScreen(collection: state.extra! as String),
      ),
      GoRoute(
        path: '/pdf',
        builder: (context, state) {
          final args = state.extra! as Map<String, String>;
          return PdfViewerScreen(
            title: args['title'] ?? 'Document',
            url: args['url'] ?? '',
          );
        },
      ),
    ],
  );
});
