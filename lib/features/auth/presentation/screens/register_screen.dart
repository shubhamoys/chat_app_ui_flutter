import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:synq/core/theme/spacing/app_spacing.dart';
import 'package:synq/core/widgets/inputs/app_text_field.dart';
import 'package:synq/core/widgets/buttons/app_button.dart';
import 'package:synq/features/auth/domain/providers/auth_provider.dart';
import 'package:synq/features/auth/data/models/register_dto.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _nameFocusNode = FocusNode();
  final _usernameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocusNode.dispose();
    _usernameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      final registerDto = RegisterDto(
        name: _nameController.text.trim(),
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      final success = await ref.read(authProvider.notifier).register(registerDto);

      if (success && mounted) {
        // Navigate to verify email screen
        context.go('/verify-email');
      }
    }
  }

  void _navigateToLogin() {
    context.go('/login');
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }
    return null;
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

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
                          'Create Account',
                          style: textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Name Field
                      SizedBox(
                        width: double.infinity,
                        child: AppTextField(
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          labelText: 'Full Name',
                          hintText: 'Enter your full name',
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          prefixIcon: const Icon(Icons.person_outline),
                          validator: _validateName,
                          onSubmitted: (_) {
                            _usernameFocusNode.requestFocus();
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Username Field
                      SizedBox(
                        width: double.infinity,
                        child: AppTextField(
                          controller: _usernameController,
                          focusNode: _usernameFocusNode,
                          labelText: 'Username',
                          hintText: 'Choose a username',
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          prefixIcon: const Icon(Icons.alternate_email),
                          validator: _validateUsername,
                          onSubmitted: (_) {
                            _emailFocusNode.requestFocus();
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Email Field
                      SizedBox(
                        width: double.infinity,
                        child: AppTextField(
                          controller: _emailController,
                          focusNode: _emailFocusNode,
                          labelText: 'Email',
                          hintText: 'Enter your email address',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: const Icon(Icons.email_outlined),
                          validator: _validateEmail,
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
                          hintText: 'Create a password',
                          validator: _validatePassword,
                          onSubmitted: (_) {
                            _confirmPasswordFocusNode.requestFocus();
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Confirm Password Field
                      SizedBox(
                        width: double.infinity,
                        child: AppTextFieldConstructors.password(
                          controller: _confirmPasswordController,
                          focusNode: _confirmPasswordFocusNode,
                          labelText: 'Confirm Password',
                          hintText: 'Confirm your password',
                          validator: _validateConfirmPassword,
                          onSubmitted: (_) {
                            _handleRegister();
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.l),

                      // Register Button
                      Center(
                        child: AppButton(
                          onPressed: _handleRegister,
                          text: 'Create Account',
                          width: double.infinity,
                          isLoading: isLoading,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Login Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already have an account?'),
                          TextButton(
                            onPressed: _navigateToLogin,
                            child: const Text('Sign In'),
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
