import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/login_dto.dart';
import '../../data/models/register_dto.dart';
import '../../data/models/verify_email_dto.dart';
import '../../../../shared/models/models.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/websocket_service.dart';
import '../../../../core/services/notification_service.dart';

part 'auth_provider.g.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  emailVerificationPending,
  error,
}

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? token;
  final String? error;

  const AuthState({
    required this.status,
    this.user,
    this.token,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? token,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      token: token ?? this.token,
      error: error ?? this.error,
    );
  }

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null && token != null;
  bool get isLoading => status == AuthStatus.loading;
  bool get hasError => status == AuthStatus.error && error != null;
  bool get needsEmailVerification =>
      status == AuthStatus.emailVerificationPending;

  @override
  String toString() {
    return 'AuthState(status: $status, user: ${user?.username}, hasToken: ${token != null}, error: $error)';
  }
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  late final ApiService _apiService;
  late final StorageService _storageService;
  late final WebSocketService _webSocketService;
  late final NotificationService _notificationService;

  @override
  AuthState build() {
    _apiService = ApiService.instance;
    _storageService = StorageService.instance;
    _webSocketService = WebSocketService.instance;
    _notificationService = NotificationService.instance;

    // Initialize auth state from storage
    _initializeAuth();

    return const AuthState(status: AuthStatus.initial);
  }

  Future<void> _initializeAuth() async {
    try {
      await _apiService.loadAuthToken();
      final token = _storageService.getAuthToken();
      final user = _storageService.getUserData();

      if (token != null && user != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          token: token,
        );

        // Connect to WebSocket asynchronously (don't block auth state)
        _webSocketService.connect(token).catchError((error) {
          print(
              '[Auth] WebSocket connection failed during initialization: $error');
        });
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      print('[Auth] Error initializing auth: $e');
      state = AuthState(
        status: AuthStatus.error,
        error: 'Failed to initialize authentication',
      );
    }
  }

  // Register
  Future<bool> register(RegisterDto registerDto) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final response = await _apiService.client.register(registerDto);

      if (response.success && response.data != null) {
        try {
          // Extract user data from response according to new API format
          final usersSection = response.data!['users'] as Map<String, dynamic>?;

          if (usersSection != null) {
            final user = User.fromJson(usersSection);

            await _notificationService.showSuccess(response.message);
            state = AuthState(
              status: AuthStatus.emailVerificationPending,
              user: user, // Store user data for verification step
            );
            return true;
          } else {
            throw Exception('Invalid registration response: missing user data');
          }
        } catch (e) {
          print('[Auth] Register parsing error: $e');
          throw Exception('Failed to parse registration response: $e');
        }
      } else {
        await _notificationService.showError(response.message);
        state = AuthState(
          status: AuthStatus.error,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      final errorMessage = 'Registration failed: $e';
      await _notificationService.showError(errorMessage);
      state = AuthState(
        status: AuthStatus.error,
        error: errorMessage,
      );
      return false;
    }
  }

  // Verify email
  Future<bool> verifyEmail(VerifyEmailDto verifyEmailDto) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final response = await _apiService.client.verifyEmail(verifyEmailDto);

      if (response.success && response.data != null) {
        try {
          // Extract token and user data from response according to new API format
          final userSection = response.data!['user'] as Map<String, dynamic>?;

          if (userSection != null) {
            // Extract token from user data
            final token = userSection['token'] as String?;

            if (token != null) {
              // Create user data without token field for parsing
              final userDataForParsing = Map<String, dynamic>.from(userSection);
              userDataForParsing.remove('token');

              final user = User.fromJson(userDataForParsing);

              // Save to storage
              await _storageService.saveAuthToken(token);
              await _storageService.saveUserData(user);
              await _apiService.saveAuthToken(token);

              // Update state to authenticated (user goes directly to chat)
              state = AuthState(
                status: AuthStatus.authenticated,
                user: user,
                token: token,
              );

              // Connect to WebSocket asynchronously (don't block verification completion)
              _webSocketService.connect(token).catchError((error) {
                print(
                    '[Auth] WebSocket connection failed during verification: $error');
              });

              await _notificationService
                  .showSuccess('Email verified! Welcome, ${user.name}!');
              return true;
            } else {
              throw Exception('Invalid verification response: missing token');
            }
          } else {
            throw Exception('Invalid verification response: missing user data');
          }
        } catch (e) {
          print('[Auth] Email verification parsing error: $e');
          throw Exception('Failed to parse verification response: $e');
        }
      } else {
        await _notificationService.showError(response.message);
        state = AuthState(
          status: AuthStatus.error,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      final errorMessage = 'Email verification failed: $e';
      await _notificationService.showError(errorMessage);
      state = AuthState(
        status: AuthStatus.error,
        error: errorMessage,
      );
      return false;
    }
  }

  // Login
  Future<bool> login(LoginDto loginDto) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final response = await _apiService.client.login(loginDto);

      if (response.success && response.data != null) {
        try {
          // Extract token and user data from response according to API doc
          final usersSection = response.data!['user'] as Map<String, dynamic>?;
          final token = usersSection?['token'] as String?;

          if (token != null && usersSection != null) {
            // Create user data and remove token field
            final userDataForParsing = Map<String, dynamic>.from(usersSection);
            userDataForParsing.remove('token');

            final user = User.fromJson(userDataForParsing);

            // Save to storage
            await _storageService.saveAuthToken(token);
            await _storageService.saveUserData(user);
            await _apiService.saveAuthToken(token);

            // Update state first (don't block on WebSocket connection)
            state = AuthState(
              status: AuthStatus.authenticated,
              user: user,
              token: token,
            );

            // Connect to WebSocket asynchronously (don't block login completion)
            _webSocketService.connect(token).catchError((error) {
              print('[Auth] WebSocket connection failed during login: $error');
            });

            await _notificationService
                .showSuccess('Welcome back, ${user.name}!');
            return true;
          } else {
            throw Exception(
                'Invalid login response: missing token or user data');
          }
        } catch (e) {
          print('[Auth] Login parsing error: $e');
          throw Exception('Failed to parse login response: $e');
        }
      } else {
        await _notificationService.showError(response.message);
        state = AuthState(
          status: AuthStatus.error,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      final errorMessage = 'Login failed: $e';
      await _notificationService.showError(errorMessage);
      state = AuthState(
        status: AuthStatus.error,
        error: errorMessage,
      );
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      // Call logout API (optional - JWT will expire anyway)
      await _apiService.safeApiCall(() => _apiService.client.logout());
    } catch (e) {
      print('[Auth] Logout API call failed: $e');
    }

    // Disconnect WebSocket
    _webSocketService.disconnect();

    // Clear storage
    await _storageService.logout();
    await _apiService.removeAuthToken();

    // Update state
    state = const AuthState(status: AuthStatus.unauthenticated);

    await _notificationService.showInfo('Logged out successfully');
  }

  // Update profile
  Future<bool> updateProfile(UpdateProfileDto updateProfileDto) async {
    if (!state.isAuthenticated) return false;

    try {
      final response = await _apiService.client.updateProfile(updateProfileDto);

      if (response.success && response.data != null) {
        try {
          // Extract user data from response according to API format
          final usersSection = response.data!['users'] as Map<String, dynamic>?;

          if (usersSection != null) {
            final updatedUser = User.fromJson(usersSection);

            // Save to storage
            await _storageService.saveUserData(updatedUser);

            // Update state
            state = state.copyWith(user: updatedUser);

            await _notificationService.showSuccess(response.message);
            return true;
          } else {
            throw Exception('Invalid update response: missing user data');
          }
        } catch (e) {
          print('[Auth] Update profile parsing error: $e');
          throw Exception('Failed to parse update response: $e');
        }
      } else {
        await _notificationService.showError(response.message);
        return false;
      }
    } catch (e) {
      final errorMessage = 'Failed to update profile: $e';
      await _notificationService.showError(errorMessage);
      print('[Auth] Update profile error: $e');
      return false;
    }
  }

  // Get current user profile
  Future<void> refreshUserProfile() async {
    if (!state.isAuthenticated) return;

    try {
      final response = await _apiService.client.getProfile();

      if (response.success && response.data != null) {
        final userData = response.data!['user'] as Map<String, dynamic>?;
        if (userData != null) {
          final user = User.fromJson(userData);

          // Save to storage
          await _storageService.saveUserData(user);

          // Update state
          state = state.copyWith(user: user);
        }
      }
    } catch (e) {
      print('[Auth] Refresh profile error: $e');
    }
  }

  // Clear error state
  void clearError() {
    if (state.hasError) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: null,
      );
    }
  }
}

// Provider
final authProvider = authNotifierProvider;

// Convenience providers
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

final authStatusProvider = Provider<AuthStatus>((ref) {
  return ref.watch(authProvider).status;
});
