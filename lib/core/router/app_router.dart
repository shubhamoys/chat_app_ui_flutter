import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:synq/features/splash/presentation/screens/splash_screen.dart';
import 'package:synq/features/auth/presentation/screens/login_screen.dart';
import 'package:synq/features/auth/presentation/screens/register_screen.dart';
import 'package:synq/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:synq/features/main/presentation/screens/main_navigation_screen.dart';
import 'package:synq/features/auth/domain/providers/auth_provider.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chat $conversationId')),
      body: const Center(
        child: Text('Chat Screen - To be implemented'),
      ),
    );
  }
}

// Global router instance to prevent rebuilds
final _appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    // Find the ProviderScope and read auth state
    try {
      final container = ProviderScope.containerOf(context);
      final authState = container.read(authProvider);

      final isAuthenticated = authState.isAuthenticated;
      final needsEmailVerification = authState.needsEmailVerification;
      final isAuthRoute = ['/login', '/register', '/verify-email']
          .contains(state.matchedLocation);
      final isRootRoute = state.matchedLocation == '/';

      // If loading or initial, allow splash screen to handle navigation (only on app start)
      if ((authState.status == AuthStatus.loading ||
          authState.status == AuthStatus.initial) && isRootRoute) {
        return null; // Stay on splash screen
      }

      // If user needs email verification, redirect to verify email screen
      if (needsEmailVerification && state.matchedLocation != '/verify-email') {
        return '/verify-email';
      }

      // If not authenticated and trying to access protected routes
      if (!isAuthenticated && !needsEmailVerification && !isAuthRoute && !isRootRoute) {
        return '/login';
      }

      // If authenticated and trying to access auth routes
      if (isAuthenticated && isAuthRoute) {
        return '/chats';
      }

      return null;
    } catch (e) {
      // If we can't access the provider scope, don't redirect
      print('[Router] Could not access auth state: $e');
      return null;
    }
  },
  routes: [
      // Splash route
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),

      // Authentication routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const VerifyEmailScreen(),
      ),

      // Main app routes with bottom navigation
      GoRoute(
        path: '/chats',
        builder: (context, state) => const MainNavigationScreen(initialIndex: 0),
        routes: [
          GoRoute(
            path: ':conversationId',
            builder: (context, state) => ChatScreen(
              conversationId: state.pathParameters['conversationId']!,
            ),
          ),
        ],
      ),

      GoRoute(
        path: '/friends',
        builder: (context, state) => const MainNavigationScreen(initialIndex: 1),
      ),

      GoRoute(
        path: '/profile',
        builder: (context, state) => const MainNavigationScreen(initialIndex: 2),
      ),
    ],

    // Error handling
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
);

// Router provider that returns the stable router instance
final appRouterProvider = Provider<GoRouter>((ref) {
  return _appRouter;
});

// Backwards compatibility
final appRouter = appRouterProvider;

// Route names for easy navigation
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyEmail = '/verify-email';
  static const String chatList = '/chats';
  static const String friends = '/friends';
  static const String profile = '/profile';

  // Helper method to navigate to chat
  static String chat(String conversationId) => '/chats/$conversationId';
}
