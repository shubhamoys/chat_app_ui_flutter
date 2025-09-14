import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:synq/core/theme/colors/app_colors.dart';
import 'package:synq/features/auth/domain/providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasNavigated = false;
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _startSplashTimer();
  }

  void _startSplashTimer() {
    // Wait for minimum splash duration, then check auth state
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && !_hasNavigated) {
        _checkAuthStatus();
      }
    });
  }

  void _checkAuthStatus() {
    if (_hasNavigated) return;

    final authState = ref.read(authProvider);

    // Only navigate if auth state is determined (not loading/initial)
    if (authState.status != AuthStatus.loading &&
        authState.status != AuthStatus.initial) {
      _hasNavigated = true;
      _isInitialLoad = false; // Mark initial load as complete

      if (authState.isAuthenticated) {
        if (mounted) context.go('/chats');
      } else if (authState.needsEmailVerification) {
        if (mounted) context.go('/verify-email');
      } else {
        if (mounted) context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen for auth state changes and navigate accordingly (only during initial load)
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (!_hasNavigated && _isInitialLoad && mounted) {
        // Check if auth state is now determined
        if (next.status != AuthStatus.loading && next.status != AuthStatus.initial) {
          _checkAuthStatus();
          _isInitialLoad = false; // Mark initial load as complete
        }
      }
    });

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/icons/synq-logo.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // App Name
            Text(
              'Synq',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 8),

            // Tagline
            Text(
              'Connect. Chat. Sync.',
              style: TextStyle(
                fontSize: 16,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 48),

            // Loading indicator
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
