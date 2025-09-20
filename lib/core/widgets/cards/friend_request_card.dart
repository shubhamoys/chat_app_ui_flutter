import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../shared/models/models.dart';
import '../../theme/spacing/app_spacing.dart';
import 'user_card.dart';

class FriendRequestCard extends StatelessWidget {
  final FriendRequest request;
  final bool isReceived;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;
  final bool isLoading;

  const FriendRequestCard({
    super.key,
    required this.request,
    required this.isReceived,
    this.onAccept,
    this.onReject,
    this.onCancel,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final user = isReceived ? request.fromUser : request.toUser;

    if (user == null) {
      return _buildErrorCard(context);
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info section
          UserCard(
            user: user,
            showOnlineIndicator: isReceived,
            showLastSeen: false,
            subtitle: _getSubtitle(context),
            onTap: () {
              // TODO: Navigate to user profile
            },
            padding: EdgeInsets.zero,
          ),

          const SizedBox(height: AppSpacing.m),

          // Action buttons section
          if (isReceived)
            _buildReceivedRequestActions(context)
          else
            _buildSentRequestActions(context),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: theme.colorScheme.error,
            size: 48,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unable to load user',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'This friend request contains invalid user data',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceivedRequestActions(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        // Accept button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isLoading ? null : onAccept,
            icon: isLoading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.onPrimary,
                      ),
                    ),
                  )
                : const Icon(Icons.check, size: 18),
            label: Text(isLoading ? 'Accepting...' : 'Accept'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.m),

        // Reject button
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isLoading ? null : onReject,
            icon: const Icon(Icons.close, size: 18),
            label: const Text('Decline'),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(color: theme.colorScheme.error),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSentRequestActions(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        // Status indicator (takes equal space as button would)
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.s,
            ),
            decoration: BoxDecoration(
              color: _getStatusColor(context).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _getStatusColor(context).withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getStatusIcon(),
                  size: 16,
                  color: _getStatusColor(context),
                ),
                const SizedBox(width: AppSpacing.s),
                Text(
                  _getStatusText(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _getStatusColor(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.m),

        // Cancel button (takes equal space as status indicator) - only for pending
        Expanded(
          child: request.isPending
              ? OutlinedButton.icon(
                  onPressed: isLoading ? null : onCancel,
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurface.withOpacity(0.7),
                    side: BorderSide(
                      color: theme.colorScheme.onSurface.withOpacity(0.3),
                    ),
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                )
              : const SizedBox.shrink(), // Empty space for non-pending requests
        ),
      ],
    );
  }

  String _getSubtitle(BuildContext context) {
    final createdAt = request.createdAt ?? DateTime.now();
    final timeText = timeago.format(createdAt, locale: 'en_short');

    if (isReceived) {
      return 'Sent you a friend request • $timeText';
    } else {
      switch (request.status) {
        case FriendRequestStatus.pending:
          return 'Friend request sent • $timeText';
        case FriendRequestStatus.accepted:
          return 'Request accepted • $timeText';
        case FriendRequestStatus.rejected:
          return 'Request declined • $timeText';
        default:
          return 'Friend request • $timeText';
      }
    }
  }

  Color _getStatusColor(BuildContext context) {
    final theme = Theme.of(context);

    switch (request.status) {
      case FriendRequestStatus.pending:
        return Colors.orange;
      case FriendRequestStatus.accepted:
        return Colors.green;
      case FriendRequestStatus.rejected:
        return theme.colorScheme.error;
      default:
        return theme.colorScheme.onSurface.withOpacity(0.6);
    }
  }

  IconData _getStatusIcon() {
    switch (request.status) {
      case FriendRequestStatus.pending:
        return Icons.schedule;
      case FriendRequestStatus.accepted:
        return Icons.check_circle;
      case FriendRequestStatus.rejected:
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _getStatusText() {
    switch (request.status) {
      case FriendRequestStatus.pending:
        return 'Pending';
      case FriendRequestStatus.accepted:
        return 'Accepted';
      case FriendRequestStatus.rejected:
        return 'Declined';
      default:
        return 'Unknown';
    }
  }
}

// Variant for compact display in lists
class CompactFriendRequestCard extends StatelessWidget {
  final FriendRequest request;
  final bool isReceived;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;
  final bool isLoading;

  const CompactFriendRequestCard({
    super.key,
    required this.request,
    required this.isReceived,
    this.onAccept,
    this.onReject,
    this.onCancel,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final user = isReceived ? request.fromUser : request.toUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    return CompactUserCard(
      user: user,
      showOnlineIndicator: isReceived,
      trailing: isReceived
          ? _buildCompactReceivedActions(context)
          : _buildCompactSentActions(context),
    );
  }

  Widget _buildCompactReceivedActions(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: isLoading ? null : onAccept,
          icon: const Icon(Icons.check, color: Colors.green),
          iconSize: 20,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          tooltip: 'Accept',
        ),
        IconButton(
          onPressed: isLoading ? null : onReject,
          icon: Icon(Icons.close, color: Theme.of(context).colorScheme.error),
          iconSize: 20,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          tooltip: 'Decline',
        ),
      ],
    );
  }

  Widget _buildCompactSentActions(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          _getStatusIcon(),
          size: 16,
          color: _getStatusColor(context),
        ),
        if (request.isPending) ...[
          const SizedBox(width: AppSpacing.s),
          IconButton(
            onPressed: isLoading ? null : onCancel,
            icon: Icon(
              Icons.cancel_outlined,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            iconSize: 18,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: 'Cancel request',
          ),
        ],
      ],
    );
  }

  Color _getStatusColor(BuildContext context) {
    final theme = Theme.of(context);

    switch (request.status) {
      case FriendRequestStatus.pending:
        return Colors.orange;
      case FriendRequestStatus.accepted:
        return Colors.green;
      case FriendRequestStatus.rejected:
        return theme.colorScheme.error;
      default:
        return theme.colorScheme.onSurface.withOpacity(0.6);
    }
  }

  IconData _getStatusIcon() {
    switch (request.status) {
      case FriendRequestStatus.pending:
        return Icons.schedule;
      case FriendRequestStatus.accepted:
        return Icons.check_circle;
      case FriendRequestStatus.rejected:
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }
}