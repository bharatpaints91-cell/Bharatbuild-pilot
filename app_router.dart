import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/providers/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_verification_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/leads/presentation/site_list_screen.dart';
import '../../features/leads/presentation/create_site_screen.dart';
import '../../features/timeline/presentation/timeline_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      if (state.matchedLocation == '/splash') return null;
      if (authAsync.isLoading) return '/splash';

      final isLoggedIn = authAsync.value != null;
      final isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/verify';

      if (!isLoggedIn && !isLoggingIn) return '/login';
      if (isLoggedIn && isLoggingIn) return '/';
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Page not found',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login',  builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/verify',
        builder: (_, state) =>
            OtpVerificationScreen(phone: state.extra as String),
      ),
      GoRoute(path: '/', builder: (_, __) => const SiteListScreen()),
      GoRoute(path: '/create-site', builder: (_, __) => const CreateSiteScreen()),
      GoRoute(
        path: '/timeline/:leadId',
        builder: (_, state) =>
            TimelineScreen(leadId: state.pathParameters['leadId']!),
      ),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    ],
  );
});
