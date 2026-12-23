import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/provider/auth_provider.dart';
import '../features/auth/view/login_screen.dart';
import '../features/home/nav_bar.dart';
import '../features/onboarding/provider/onboarding_provider.dart';
import '../features/onboarding/views/onboarding_view.dart';
import '../features/splash/view/splash_screen.dart';

final splashMinimumDurationProvider = FutureProvider<void>((ref) async {
  await Future<void>.delayed(const Duration(seconds: 3));
});

final routerProvider = Provider<GoRouter>((ref) {
  final routerListenable = _RouterListenable(ref);
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: routerListenable,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final onboarding = ref.read(onboardingCompletedProvider);
      final splashDelay = ref.read(splashMinimumDurationProvider);
      final location = state.matchedLocation;

      if (!splashDelay.hasValue && location != '/splash') {
        return '/splash';
      }

      if (!splashDelay.hasValue && location == '/splash') {
        return null;
      }

      if (auth.isRestoring) {
        return location == '/splash' ? null : '/splash';
      }

      if (auth.isAuthenticated) {
        if (location == '/splash' ||
            location == '/login' ||
            location == '/onboarding') {
          return '/home';
        }
        return null;
      }

      if (onboarding.hasError || onboarding.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      if (location == '/splash') {
        return onboarding.value == true ? '/login' : '/onboarding';
      }

      if (location == '/login' || location == '/onboarding') return null;
      return '/login';
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingView(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeShell()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    routerListenable.dispose();
  });
  return router;
});

class _RouterListenable extends ChangeNotifier {
  _RouterListenable(this._ref) {
    _ref.listen(authProvider, (previous, next) {
      final authChanged = previous?.isAuthenticated != next.isAuthenticated;
      final restoreFinished =
          previous?.isRestoring == true && next.isRestoring == false;
      if (authChanged || restoreFinished) notifyListeners();
    });
    _ref.listen(onboardingCompletedProvider, (previous, next) {
      if (previous != next) notifyListeners();
    });
    _ref.listen(splashMinimumDurationProvider, (previous, next) {
      if (previous?.isLoading != next.isLoading) notifyListeners();
    });
  }

  final Ref _ref;
}
