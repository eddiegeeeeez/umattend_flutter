import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/events/events_screen.dart';
import '../../presentation/screens/events/event_detail_screen.dart';
import '../../presentation/screens/events/create_event_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/attendance/qr_scanner_screen.dart';
import '../../presentation/screens/attendance/attendance_history_screen.dart';
import '../../presentation/screens/shell/app_shell.dart';

/// GoRouter configuration with auth redirect and nested navigation
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/events',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login';

      // While auth state is still loading (initial check), don't redirect.
      // This prevents the flash-to-login-then-back-to-events issue.
      if (authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading) {
        return null;
      }

      final isLoggedIn = authState.isAuthenticated;

      // If not logged in and not on login page, redirect to login
      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }

      // If logged in and on login page, redirect to events
      if (isLoggedIn && isLoggingIn) {
        return '/events';
      }

      return null;
    },
    routes: [
      // Login route (no shell)
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),

      // Main app shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/events',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const EventsScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
            routes: [
              GoRoute(
                path: 'create',
                pageBuilder: (context, state) => CustomTransitionPage(
                  key: state.pageKey,
                  child: const CreateEventScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      )),
                      child: child,
                    );
                  },
                ),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final eventId = state.pathParameters['id']!;
                  return CustomTransitionPage(
                    key: state.pageKey,
                    child: EventDetailScreen(eventId: eventId),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/scanner',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const QRScannerScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const AttendanceHistoryScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const ProfileScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
        ],
      ),
    ],
  );
});
