import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/security_settings_screen.dart';
import '../../features/cards/presentation/screens/cards_screen.dart';
import '../../features/transactions/presentation/screens/transactions_screen.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/state_views.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authStatus = ref.watch(
    authNotifierProvider.select((state) => state.status),
  );

  return GoRouter(
    initialLocation: '/cards',
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.matchedLocation;

      if (authStatus == AuthStatus.initializing) {
        return path == '/splash' ? null : '/splash';
      }

      if (authStatus == AuthStatus.unauthenticated) {
        return path == '/login' ? null : '/login';
      }

      if (authStatus == AuthStatus.authenticated &&
          (path == '/login' || path == '/splash')) {
        return '/cards';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const Scaffold(
          body: LoadingStateView(message: 'Verificando sesión segura...'),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ResponsiveScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cards',
                builder: (context, state) => const CardsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (context, state) => const AnalyticsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/security',
                builder: (context, state) => const SecuritySettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
