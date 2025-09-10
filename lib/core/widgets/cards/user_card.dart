import 'package:synq/shared/models/user.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';

class UserCard extends StatelessWidget {
  final User user;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Widget? leading;
  final String? subtitle;
  final bool showOnlineIndicator;
  final bool showLastSeen;
  final double? avatarSize;
  final Color? backgroundColor;
  final Color? avatarBackgroundColor;
  final Color? textColor;
  final Color? subtitleColor;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool isSelected;
  final Color? selectedColor;
  final bool dense;

  const UserCard({
    super.key,
    required this.user,
    this.onTap,
    this.trailing,
    this.leading,
    this.subtitle,
    this.showOnlineIndicator = true,
    this.showLastSeen = false,
    this.avatarSize,
    this.backgroundColor,
    this.avatarBackgroundColor,
    this.textColor,
    this.subtitleColor,
    this.titleStyle,
    this.subtitleStyle,
    this.padding,
    this.borderRadius = 8.0,
    this.isSelected = false,
    this.selectedColor,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Default colors and styles
    final defaultBackgroundColor = backgroundColor ??
        (isSelected
            ? (selectedColor ?? colorScheme.primaryContainer)
            : Colors.transparent);
    final defaultTextColor = textColor ?? colorScheme.onSurface;
    final defaultSubtitleColor =
        subtitleColor ?? colorScheme.onSurface.withOpacity(0.6);

    final defaultTitleStyle = titleStyle ??
        (dense
            ? textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)
            : textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600));

    final defaultSubtitleStyle =
        subtitleStyle ?? (dense ? textTheme.bodySmall : textTheme.bodyMedium);

    final defaultPadding = padding ??
        EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: dense ? AppSpacing.s : AppSpacing.m,
        );

    final defaultAvatarSize = avatarSize ?? (dense ? 40.0 : 48.0);

    return Material(
      color: defaultBackgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(
          padding: defaultPadding,
          child: Row(
            children: [
              // Leading widget or avatar
              if (leading != null)
                leading!
              else
                _buildAvatar(context, defaultAvatarSize),

              const SizedBox(width: AppSpacing.m),

              // User info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Name with online indicator
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.name,
                            style: defaultTitleStyle?.copyWith(
                                color: defaultTextColor),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (showOnlineIndicator && user.isOnline == true)
                          _buildOnlineIndicator(context),
                      ],
                    ),

                    // Subtitle
                    if (_getSubtitle().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          _getSubtitle(),
                          style: defaultSubtitleStyle?.copyWith(
                              color: defaultSubtitleColor),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),

              // Trailing widget
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.s),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, double size) {
    final colorScheme = Theme.of(context).colorScheme;
    final defaultAvatarBg =
        avatarBackgroundColor ?? colorScheme.primaryContainer;

    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: defaultAvatarBg,
          ),
          child: user.displayPicture != null && user.displayPicture!.isNotEmpty
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: user.displayPicture!,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        _buildInitials(context, size),
                    errorWidget: (context, url, error) =>
                        _buildInitials(context, size),
                  ),
                )
              : _buildInitials(context, size),
        ),

        // Online indicator
        if (showOnlineIndicator && user.isOnline == true)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInitials(BuildContext context, double size) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final initials = _getUserInitials();
    final fontSize = size * 0.4;

    return Center(
      child: Text(
        initials,
        style: textTheme.titleMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOnlineIndicator(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(left: AppSpacing.xs),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.green,
      ),
    );
  }

  String _getUserInitials() {
    final nameParts = user.name.trim().split(' ');
    if (nameParts.isEmpty) return 'U';

    if (nameParts.length == 1) {
      return nameParts[0].substring(0, 1).toUpperCase();
    }

    return '${nameParts.first.substring(0, 1)}${nameParts.last.substring(0, 1)}'
        .toUpperCase();
  }

  String _getSubtitle() {
    if (subtitle != null) return subtitle!;

    if (showLastSeen && user.lastActive != null) {
      if (user.isOnline == true) {
        return 'Online';
      } else {
        return 'Last seen ${_formatLastSeen(user.lastActive!)}';
      }
    }

    if (user.email != null && user.email!.isNotEmpty) {
      return user.email!;
    }

    return '';
  }

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${(difference.inDays / 7).floor()}w ago';
    }
  }
}

// Specialized user card variants
class CompactUserCard extends StatelessWidget {
  final User user;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showOnlineIndicator;

  const CompactUserCard({
    super.key,
    required this.user,
    this.onTap,
    this.trailing,
    this.showOnlineIndicator = true,
  });

  @override
  Widget build(BuildContext context) {
    return UserCard(
      user: user,
      onTap: onTap,
      trailing: trailing,
      showOnlineIndicator: showOnlineIndicator,
      dense: true,
      avatarSize: 36,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
    );
  }
}

class SelectableUserCard extends StatelessWidget {
  final User user;
  final bool isSelected;
  final ValueChanged<bool>? onSelectionChanged;
  final Widget? trailing;
  final bool showOnlineIndicator;

  const SelectableUserCard({
    super.key,
    required this.user,
    this.isSelected = false,
    this.onSelectionChanged,
    this.trailing,
    this.showOnlineIndicator = true,
  });

  @override
  Widget build(BuildContext context) {
    return UserCard(
      user: user,
      isSelected: isSelected,
      onTap: onSelectionChanged != null
          ? () => onSelectionChanged!(!isSelected)
          : null,
      trailing: trailing ??
          (onSelectionChanged != null
              ? Checkbox(
                  value: isSelected,
                  onChanged: (bool? value) =>
                      onSelectionChanged?.call(value ?? false),
                )
              : null),
      showOnlineIndicator: showOnlineIndicator,
    );
  }
}

class ConversationUserCard extends StatelessWidget {
  final User user;
  final VoidCallback? onTap;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final bool showOnlineIndicator;

  const ConversationUserCard({
    super.key,
    required this.user,
    this.onTap,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.showOnlineIndicator = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return UserCard(
      user: user,
      onTap: onTap,
      subtitle: lastMessage ?? 'No messages yet',
      showOnlineIndicator: showOnlineIndicator,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (lastMessageTime != null)
            Text(
              _formatMessageTime(lastMessageTime!),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          if (unreadCount > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              constraints: const BoxConstraints(minWidth: 20),
              child: Text(
                unreadCount > 99 ? '99+' : unreadCount.toString(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatMessageTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(time.year, time.month, time.day);

    if (messageDay == today) {
      // Today: show time
      final hour = time.hour.toString().padLeft(2, '0');
      final minute = time.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (messageDay == today.subtract(const Duration(days: 1))) {
      // Yesterday
      return 'Yesterday';
    } else if (now.difference(messageDay).inDays < 7) {
      // This week: show day name
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[time.weekday - 1];
    } else {
      // Older: show date
      final day = time.day.toString().padLeft(2, '0');
      final month = time.month.toString().padLeft(2, '0');
      return '$day/$month';
    }
  }
}
