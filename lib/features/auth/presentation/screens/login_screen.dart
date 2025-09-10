import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:synq/core/theme/spacing/app_spacing.dart';
import 'package:synq/core/widgets/buttons/app_button.dart';
import 'package:synq/core/widgets/inputs/app_text_field.dart';
import 'package:synq/features/auth/domain/providers/auth_provider.dart';
import 'package:synq/features/auth/data/models/login_dto.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      final loginDto = LoginDto(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
      );

      final success = await ref.read(authProvider.notifier).login(loginDto);

      if (success && mounted) {
        // Navigate to chat list on successful login
        context.go('/chats');
      }
    }
  }

  void _navigateToRegister() {
    context.go('/register');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    // Listen for authentication changes
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.isAuthenticated && mounted) {
        // Navigate to chat list on successful authentication
        context.go('/chats');
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Header
                      Center(
                        child: Text(
                          'Welcome Back',
                          style: textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Username Field
                      SizedBox(
                        width: double.infinity,
                        child: AppTextField(
                          controller: _usernameController,
                          focusNode: _usernameFocusNode,
                          labelText: 'Username',
                          hintText: 'Enter your username',
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          prefixIcon: const Icon(Icons.person_outline),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Username is required';
                            }
                            return null;
                          },
                          onSubmitted: (_) {
                            _passwordFocusNode.requestFocus();
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Password Field
                      SizedBox(
                        width: double.infinity,
                        child: AppTextFieldConstructors.password(
                          controller: _passwordController,
                          focusNode: _passwordFocusNode,
                          labelText: 'Password',
                          hintText: 'Enter your password',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password is required';
                            }
                            return null;
                          },
                          onSubmitted: (_) {
                            _handleLogin();
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.l),

                      // Login Button
                      Center(
                        child: AppButton(
                          onPressed: _handleLogin,
                          text: 'Sign In',
                          width: double.infinity,
                          isLoading: isLoading,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Forgot Password
                      TextButton(
                        onPressed: () {
                          // TODO: Implement forgot password
                        },
                        child: const Text('Forgot Password?'),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Registration Prompt
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account?"),
                          TextButton(
                            onPressed: _navigateToRegister,
                            child: const Text('Sign Up'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
