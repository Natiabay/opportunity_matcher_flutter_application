import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:scholarpath/features/auth/presentation/pages/login_page.dart';
import 'package:scholarpath/features/auth/presentation/pages/signup_page.dart';
import 'package:scholarpath/features/auth/presentation/providers/auth_provider.dart';
import 'package:scholarpath/features/notifications/presentation/pages/notifications_page.dart';
import 'package:scholarpath/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:scholarpath/features/onboarding/presentation/pages/splash_page.dart';
import 'package:scholarpath/features/opportunities/presentation/pages/application_tracker_page.dart';
import 'package:scholarpath/features/opportunities/presentation/pages/home_page.dart';
import 'package:scholarpath/features/opportunities/presentation/pages/opportunity_detail_page.dart';
import 'package:scholarpath/features/opportunities/presentation/pages/saved_opportunities_page.dart';
import 'package:scholarpath/features/opportunities/presentation/pages/search_page.dart';
import 'package:scholarpath/features/profile/presentation/pages/profile_setup_step1_page.dart';
import 'package:scholarpath/features/profile/presentation/pages/profile_setup_step2_page.dart';
import 'package:scholarpath/features/profile/presentation/pages/profile_setup_step3_page.dart';
import 'package:scholarpath/features/profile/presentation/pages/profile_view_page.dart';
import 'package:scholarpath/features/profile/presentation/providers/profile_provider.dart';
import 'package:scholarpath/shared/widgets/sp_bottom_nav.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileAsync = ref.watch(userProfileProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      if (authState.isLoading) return null;

      final user = authState.valueOrNull;
      final location = state.matchedLocation;
      final isOnAuthPage = location.startsWith('/auth');
      final isOnSplash = location == '/splash';
      final isOnboarding = location.startsWith('/onboarding');
      final isProfileSetup = location.startsWith('/profile-setup');

      if (isOnSplash || isOnboarding) return null;

      if (user == null && !isOnAuthPage) return '/auth/login';

      if (user != null) {
        final profileComplete =
            profileAsync.valueOrNull?.profileComplete ?? false;
        if (!profileComplete && !isProfileSetup && !isOnAuthPage) {
          return '/profile-setup/step1';
        }
        if (profileComplete && (isOnAuthPage || isProfileSetup)) {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(
        path: '/auth',
        redirect: (context, state) {
          final path = state.uri.path;
          if (path == '/auth' || path == '/auth/') {
            return '/auth/login';
          }
          return null;
        },
        routes: [
          GoRoute(path: 'login', builder: (_, __) => const LoginPage()),
          GoRoute(path: 'signup', builder: (_, __) => const SignupPage()),
          GoRoute(
            path: 'forgot-password',
            builder: (_, __) => const ForgotPasswordPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/profile-setup',
        routes: [
          GoRoute(
            path: 'step1',
            builder: (_, __) => const ProfileSetupStep1Page(),
          ),
          GoRoute(
            path: 'step2',
            builder: (_, __) => const ProfileSetupStep2Page(),
          ),
          GoRoute(
            path: 'step3',
            builder: (_, __) => const ProfileSetupStep3Page(),
          ),
        ],
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => ScaffoldWithBottomNav(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomePage()),
          GoRoute(
            path: '/opportunities/:id',
            builder: (_, state) => OpportunityDetailPage(
              id: state.pathParameters['id']!,
            ),
          ),
          GoRoute(path: '/search', builder: (_, __) => const SearchPage()),
          GoRoute(
            path: '/saved',
            builder: (_, __) => const SavedOpportunitiesPage(),
          ),
          GoRoute(
            path: '/tracker',
            builder: (_, __) => const ApplicationTrackerPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileViewPage(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (_, __) => const NotificationsPage(),
          ),
        ],
      ),
    ],
  );
});
