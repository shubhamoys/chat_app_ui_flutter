import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_provider.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../data/models/update_profile_dto.dart';

class AccountDetailsScreen extends ConsumerStatefulWidget {
  const AccountDetailsScreen({super.key});

  @override
  ConsumerState<AccountDetailsScreen> createState() =>
      _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends ConsumerState<AccountDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();

  final _nameFocusNode = FocusNode();

  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _loadUserData() {
    final user = ref.read(authProvider).user;
    if (user != null) {
      _nameController.text = user.name;
      _usernameController.text = user.username;
      _emailController.text = user.email ?? '';
    }
  }

  void _onNameChanged() {
    final user = ref.read(authProvider).user;
    final currentName = user?.name ?? '';
    final newName = _nameController.text.trim();

    setState(() {
      _hasChanges = newName != currentName && newName.isNotEmpty;
    });
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() || !_hasChanges) {
      return;
    }

    final updateDto = UpdateProfileDto(
      name: _nameController.text.trim(),
    );

    final success =
        await ref.read(authProvider.notifier).updateProfile(updateDto);

    if (success && mounted) {
      // Reset the change detection since update was successful
      setState(() {
        _hasChanges = false;
      });
    }
  }

  void _handleCancel() {
    if (_hasChanges) {
      // Show confirmation dialog
      showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard Changes'),
          content: const Text(
              'You have unsaved changes. Are you sure you want to discard them?'),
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
              child: const Text('Discard'),
            ),
          ],
        ),
      ).then((shouldDiscard) {
        if (shouldDiscard == true) {
          Navigator.of(context).pop();
        }
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleCancel,
        ),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: isLoading ? null : _handleSave,
              child: Text(
                'Save',
                style: TextStyle(
                  color: _hasChanges
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header text
                Text(
                  'Update your account information',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7),
                      ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Name Field (Editable)
                Text(
                  'Full Name',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppTextField(
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  labelText: 'Enter your full name',
                  hintText: 'John Doe',
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.words,
                  prefixIcon: const Icon(Icons.person_outline),
                  validator: _validateName,
                  onSubmitted: (_) => _handleSave(),
                ),

                const SizedBox(height: AppSpacing.l),

                // Username Field (Read-only)
                Text(
                  'Username',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppTextField(
                  controller: _usernameController,
                  labelText: 'Username',
                  prefixIcon: const Icon(Icons.alternate_email),
                  enabled: false,
                  suffixIcon: Icon(
                    Icons.lock_outline,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.4),
                    size: 20,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: AppSpacing.s, top: AppSpacing.xs),
                  child: Text(
                    'Username cannot be changed',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                  ),
                ),

                const SizedBox(height: AppSpacing.l),

                // Email Field (Read-only)
                Text(
                  'Email Address',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppTextField(
                  controller: _emailController,
                  labelText: 'Email address',
                  prefixIcon: const Icon(Icons.email_outlined),
                  enabled: false,
                  suffixIcon: Icon(
                    Icons.lock_outline,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.4),
                    size: 20,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: AppSpacing.s, top: AppSpacing.xs),
                  child: Text(
                    'Email cannot be changed',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Save Button (Alternative to app bar action)
                if (_hasChanges)
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      onPressed: _handleSave,
                      text: 'Save Changes',
                      isLoading: isLoading,
                    ),
                  ),

                const SizedBox(height: AppSpacing.xl),

                // Information card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.s),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Information',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Username and email address changes require verification and are currently not supported. You can only update your display name.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.7),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
