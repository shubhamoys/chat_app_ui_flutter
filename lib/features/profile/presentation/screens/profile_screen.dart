import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/widgets/action_rows/profile_action_row.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import 'account_details_screen.dart';
import 'app_settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});


  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile picture
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: user?.displayPicture != null
                        ? Colors.transparent
                        : Colors.grey,
                  ),
                  child: user?.displayPicture != null
                      ? ClipOval(
                          child: Image.network(
                            user!.displayPicture!,
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.person,
                                    size: 56, color: Colors.white),
                          ),
                        )
                      : const Icon(Icons.person, size: 56, color: Colors.white),
                ),
              ),

              const SizedBox(height: AppSpacing.s),

              // User name
              Text(
                user?.name ?? 'User',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.xs),

              // Username
              Text(
                '@${user?.username ?? 'username'}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.xl),

              // Settings section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Settings',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              ProfileActionRow(
                icon: Icons.settings,
                label: 'App settings',
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const AppSettingsScreen(),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        const begin = Offset(1.0, 0.0);
                        const end = Offset.zero;
                        const curve = Curves.easeInOut;

                        var tween = Tween(begin: begin, end: end).chain(
                          CurveTween(curve: curve),
                        );

                        return SlideTransition(
                          position: animation.drive(tween),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.m),

              // Account section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Account',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              // Account Details
              ProfileActionRow(
                icon: Icons.person,
                label: 'Change account details',
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const AccountDetailsScreen(),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        const begin = Offset(1.0, 0.0);
                        const end = Offset.zero;
                        const curve = Curves.easeInOut;

                        var tween = Tween(begin: begin, end: end).chain(
                          CurveTween(curve: curve),
                        );

                        return SlideTransition(
                          position: animation.drive(tween),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.s),

              // Account Password
              ProfileActionRow(
                icon: Icons.key,
                label: 'Change account password',
                onTap: () {
                  // TODO: Implement change password
                },
              ),

              const SizedBox(height: AppSpacing.s),

              // Change Profile Image
              ProfileActionRow(
                icon: Icons.camera_alt,
                label: 'Change account image',
                onTap: () {
                  // TODO: Implement change profile image
                },
              ),

              const SizedBox(height: AppSpacing.m),

              // About App section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Synq',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              // About us
              ProfileActionRow(
                icon: Icons.info_outline,
                label: 'About us',
                onTap: () {
                  // TODO: Implement about us
                },
              ),

              const SizedBox(height: AppSpacing.s),

              // Help & Feedback
              ProfileActionRow(
                icon: Icons.help_outline,
                label: 'Help & Feedback',
                onTap: () {
                  // TODO: Implement help & feedback
                },
              ),

              // Logout
              const SizedBox(height: AppSpacing.m),

              ProfileActionRow(
                icon: Icons.logout,
                label: 'Logout',
                color: Theme.of(context).colorScheme.error,
                onTap: () => _handleLogout(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
