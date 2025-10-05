import 'package:flutter/material.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';
import '../../../shared/models/models.dart';

enum MessageBubbleType {
  sent,
  received,
  system,
}

class ChatBubble extends StatelessWidget {
  final Message message;
  final MessageBubbleType type;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? bubbleColor;
  final Color? textColor;
  final Color? timestampColor;
  final TextStyle? textStyle;
  final TextStyle? timestampStyle;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool showAvatar;
  final bool showTimestamp;
  final bool showStatus;
  final Widget? avatar;
  final String? senderName;
  final Color? senderNameColor;
  final TextStyle? senderNameStyle;

  const ChatBubble({
    super.key,
    required this.message,
    required this.type,
    this.onTap,
    this.onLongPress,
    this.bubbleColor,
    this.textColor,
    this.timestampColor,
    this.textStyle,
    this.timestampStyle,
    this.maxWidth = 280,
    this.padding,
    this.margin,
    this.borderRadius = 16.0,
    this.showAvatar = false,
    this.showTimestamp = true,
    this.showStatus = true,
    this.avatar,
    this.senderName,
    this.senderNameColor,
    this.senderNameStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Default styling based on message type
    final defaultBubbleColor =
        bubbleColor ?? _getDefaultBubbleColor(colorScheme);
    final defaultTextColor = textColor ?? _getDefaultTextColor(colorScheme);
    final defaultTimestampColor =
        timestampColor ?? colorScheme.onSurface.withOpacity(0.6);

    final defaultTextStyle = textStyle ?? textTheme.bodyMedium;
    final defaultTimestampStyle = timestampStyle ??
        textTheme.bodySmall?.copyWith(
          color: defaultTimestampColor,
        );
    final defaultSenderNameStyle = senderNameStyle ??
        textTheme.bodySmall?.copyWith(
          color: senderNameColor ?? colorScheme.primary,
          fontWeight: FontWeight.w600,
        );

    final defaultPadding = padding ??
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        );

    final defaultMargin = margin ??
        const EdgeInsets.symmetric(
          vertical: AppSpacing.xs,
          horizontal: AppSpacing.m,
        );

    if (type == MessageBubbleType.system) {
      return _buildSystemMessage(
        context,
        defaultTextStyle,
        defaultTimestampStyle,
        defaultMargin,
      );
    }

    return Container(
      margin: defaultMargin,
      child: Row(
        mainAxisAlignment: type == MessageBubbleType.sent
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar for received messages
          if (type == MessageBubbleType.received && showAvatar) ...[
            _buildAvatar(context),
            const SizedBox(width: AppSpacing.s),
          ],

          // Message bubble
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: GestureDetector(
                onTap: onTap,
                onLongPress: onLongPress,
                child: Container(
                  decoration: BoxDecoration(
                    color: defaultBubbleColor,
                    borderRadius: _getBorderRadius(),
                  ),
                  padding: defaultPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Sender name for received messages in group chats
                      if (type == MessageBubbleType.received &&
                          senderName != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: Text(
                            senderName!,
                            style: defaultSenderNameStyle,
                          ),
                        ),

                      // Message content
                      _buildMessageContent(
                          context, defaultTextStyle, defaultTextColor),

                      // Timestamp and status
                      if (showTimestamp ||
                          (showStatus && type == MessageBubbleType.sent))
                        _buildMessageFooter(
                          context,
                          defaultTimestampStyle,
                          defaultTimestampColor,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Avatar for sent messages (if needed)
          if (type == MessageBubbleType.sent && showAvatar) ...[
            const SizedBox(width: AppSpacing.s),
            _buildAvatar(context),
          ],
        ],
      ),
    );
  }

  Widget _buildSystemMessage(
    BuildContext context,
    TextStyle? textStyle,
    TextStyle? timestampStyle,
    EdgeInsetsGeometry margin,
  ) {
    return Container(
      margin: margin,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.s,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message.content,
                style: textStyle?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              if (showTimestamp)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    _formatTimestamp(message.createdAt),
                    style: timestampStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(
    BuildContext context,
    TextStyle? textStyle,
    Color textColor,
  ) {
    // For now, just show text content since attachments aren't in the model
    return Text(
      message.content,
      style: textStyle?.copyWith(color: textColor),
    );
  }

  Widget _buildMessageFooter(
    BuildContext context,
    TextStyle? timestampStyle,
    Color timestampColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showTimestamp)
            Text(
              _formatTimestamp(message.createdAt),
              style: timestampStyle,
            ),
          if (showStatus && type == MessageBubbleType.sent) ...[
            const SizedBox(width: AppSpacing.xs),
            _buildMessageStatus(context, timestampColor),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageStatus(BuildContext context, Color color) {
    // Since the Message model only has isRead, we'll show read/unread status
    if (message.isRead!) {
      return Icon(
        Icons.done_all,
        size: 14,
        color: Theme.of(context).colorScheme.primary,
      );
    } else {
      return Icon(
        Icons.done,
        size: 14,
        color: color,
      );
    }
  }

  Widget _buildAvatar(BuildContext context) {
    if (avatar != null) return avatar!;

    // Try to get avatar from user data if available
    final user = message.fromUser;
    if (user?.displayPicture != null && user!.displayPicture!.isNotEmpty) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primaryContainer,
        ),
        child: ClipOval(
          child: Image.network(
            user.displayPicture!,
            width: 32,
            height: 32,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildDefaultAvatar(context),
          ),
        ),
      );
    }

    return _buildDefaultAvatar(context);
  }

  Widget _buildDefaultAvatar(BuildContext context) {
    final user = message.fromUser;
    final initials = user?.name.isNotEmpty == true
        ? user!.name.substring(0, 1).toUpperCase()
        : 'U';

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.primaryContainer,
      ),
      child: Center(
        child: Text(
          initials,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }

  BorderRadiusGeometry _getBorderRadius() {
    final radius = Radius.circular(borderRadius);
    final smallRadius = Radius.circular(borderRadius * 0.3);

    switch (type) {
      case MessageBubbleType.sent:
        return BorderRadius.only(
          topLeft: radius,
          topRight: radius,
          bottomLeft: radius,
          bottomRight: smallRadius,
        );
      case MessageBubbleType.received:
        return BorderRadius.only(
          topLeft: radius,
          topRight: radius,
          bottomLeft: smallRadius,
          bottomRight: radius,
        );
      case MessageBubbleType.system:
        return BorderRadius.circular(borderRadius);
    }
  }

  Color _getDefaultBubbleColor(ColorScheme colorScheme) {
    switch (type) {
      case MessageBubbleType.sent:
        return colorScheme.primary;
      case MessageBubbleType.received:
        return colorScheme.surfaceContainerHighest;
      case MessageBubbleType.system:
        return colorScheme.surfaceContainerHighest;
    }
  }

  Color _getDefaultTextColor(ColorScheme colorScheme) {
    switch (type) {
      case MessageBubbleType.sent:
        return colorScheme.onPrimary;
      case MessageBubbleType.received:
        return colorScheme.onSurface;
      case MessageBubbleType.system:
        return colorScheme.onSurface;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(timestamp.year, timestamp.month, timestamp.day);

    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final timeString = '$hour:$minute';

    if (messageDay == today) {
      return timeString;
    } else if (messageDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday $timeString';
    } else {
      final day = timestamp.day.toString().padLeft(2, '0');
      final month = timestamp.month.toString().padLeft(2, '0');
      return '$day/$month $timeString';
    }
  }
}
