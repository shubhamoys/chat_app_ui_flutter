import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:synq/core/theme/spacing/app_spacing.dart';
import 'package:synq/core/widgets/buttons/app_button.dart';
import 'package:synq/core/widgets/inputs/app_otp_input.dart';
import 'package:synq/features/auth/domain/providers/auth_provider.dart';
import 'package:synq/features/auth/data/models/verify_email_dto.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  String _otpValue = '';

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _handleVerify() async {
    if (_otpValue.length == 6) {
      final authState = ref.read(authProvider);

      // Get email from the user data (saved during registration)
      final email = authState.user?.email;

      if (email == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: Email not found. Please try registering again.'),
          ),
        );
        return;
      }

      final verifyEmailDto = VerifyEmailDto(
        email: email,
        otp: _otpValue,
      );

      final success = await ref.read(authProvider.notifier).verifyEmail(verifyEmailDto);

      if (success && mounted) {
        // Navigation will be handled by router guard since auth state changed to authenticated
        context.go('/chats');
      }
    } else {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the complete 6-digit code'),
        ),
      );
    }
  }

  void _handleResendOTP() {
    // TODO: Implement resend OTP logic
    print('Resend OTP');
    // Clear current OTP value
    setState(() {
      _otpValue = '';
    });
  }

  void _navigateToLogin() {
    context.go('/login');
  }

  void _onOTPChanged(String value) {
    setState(() {
      _otpValue = value;
    });
  }

  void _onOTPCompleted(String value) {
    setState(() {
      _otpValue = value;
    });
    _handleVerify();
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
                          'Verify Email',
                          style: textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Subtitle
                      Text(
                        'We sent a 6-digit code to your email',
                        style: textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // OTP Fields
                      AppOTPInputExtensions.sixDigit(
                        onChanged: _onOTPChanged,
                        onCompleted: _onOTPCompleted,
                      ),
                      const SizedBox(height: AppSpacing.l),

                      // Verify Button
                      Center(
                        child: AppButton(
                          onPressed: _handleVerify,
                          text: 'Verify Email',
                          width: double.infinity,
                          isLoading: isLoading,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),

                      // Resend OTP
                      TextButton(
                        onPressed: _handleResendOTP,
                        child: Text(
                          'Resend Code',
                          style: textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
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
