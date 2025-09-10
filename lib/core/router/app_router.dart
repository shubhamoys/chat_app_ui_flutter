import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:synq/features/splash/presentation/screens/splash_screen.dart';
import 'package:synq/features/auth/presentation/screens/login_screen.dart';
import 'package:synq/features/auth/presentation/screens/register_screen.dart';
import 'package:synq/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:synq/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:synq/features/auth/domain/providers/auth_provider.dart';

// Placeholder screens - these will be implemented in later phases

// LoginScreen moved to features/auth/presentation/screens/login_screen.dart

// RegisterScreen moved to features/auth/presentation/screens/register_screen.dart

// VerifyEmailScreen moved to features/auth/presentation/screens/verify_email_screen.dart

// ChatListScreen moved to features/chat/presentation/screens/chat_list_screen.dart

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

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Friends')),
      body: const Center(
        child: Text('Friends Screen - To be implemented'),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(
        child: Text('Profile Screen - To be implemented'),
      ),
    );
  }
}

// Router configuration with auth guards
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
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

      // Main app routes
      GoRoute(
        path: '/chats',
        builder: (context, state) => const ChatListScreen(),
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
        builder: (context, state) => const FriendsScreen(),
      ),

      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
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
