import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final VoidCallback? onBackPressed;
  final bool automaticallyImplyLeading;
  final bool showBackButton;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? shadowColor;
  final double? elevation;
  final TextStyle? titleTextStyle;
  final IconThemeData? iconTheme;
  final IconThemeData? actionsIconTheme;
  final SystemUiOverlayStyle? systemOverlayStyle;
  final bool centerTitle;
  final double? titleSpacing;
  final double toolbarHeight;
  final Widget? flexibleSpace;
  final PreferredSizeWidget? bottom;
  final ShapeBorder? shape;

  const AppAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.onBackPressed,
    this.automaticallyImplyLeading = true,
    this.showBackButton = true,
    this.backgroundColor,
    this.foregroundColor,
    this.shadowColor,
    this.elevation,
    this.titleTextStyle,
    this.iconTheme,
    this.actionsIconTheme,
    this.systemOverlayStyle,
    this.centerTitle = true,
    this.titleSpacing,
    this.toolbarHeight = kToolbarHeight,
    this.flexibleSpace,
    this.bottom,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Default styling
    final defaultBackgroundColor = backgroundColor ?? colorScheme.surface;
    final defaultForegroundColor = foregroundColor ?? colorScheme.onSurface;
    final defaultShadowColor = shadowColor ?? colorScheme.shadow;
    final defaultTitleTextStyle = titleTextStyle ??
        textTheme.titleLarge?.copyWith(
          color: defaultForegroundColor,
          fontWeight: FontWeight.w600,
        );
    final defaultIconTheme = iconTheme ??
        IconThemeData(
          color: defaultForegroundColor,
          size: 24.0,
        );
    final defaultActionsIconTheme = actionsIconTheme ?? defaultIconTheme;

    return AppBar(
      title: titleWidget ?? (title != null ? Text(title!) : null),
      actions: actions,
      leading: _buildLeading(context),
      automaticallyImplyLeading: false, // We handle this manually
      backgroundColor: defaultBackgroundColor,
      foregroundColor: defaultForegroundColor,
      shadowColor: defaultShadowColor,
      elevation: elevation ?? 1.0,
      titleTextStyle: defaultTitleTextStyle,
      iconTheme: defaultIconTheme,
      actionsIconTheme: defaultActionsIconTheme,
      systemOverlayStyle: systemOverlayStyle ?? _getSystemOverlayStyle(theme),
      centerTitle: centerTitle,
      titleSpacing: titleSpacing,
      toolbarHeight: toolbarHeight,
      flexibleSpace: flexibleSpace,
      bottom: bottom,
      shape: shape,
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (leading != null) {
      return leading;
    }

    final shouldShowBack =
        showBackButton && (automaticallyImplyLeading && _canPop(context));

    if (shouldShowBack) {
      return IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: onBackPressed ?? () => _handleBackPressed(context),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      );
    }

    return null;
  }

  bool _canPop(BuildContext context) {
    // Check if we can pop the current route
    final navigator = Navigator.maybeOf(context);
    if (navigator != null && navigator.canPop()) {
      return true;
    }

    // Check if GoRouter can pop
    return GoRouter.of(context).canPop();
  }

  void _handleBackPressed(BuildContext context) {
    if (GoRouter.of(context).canPop()) {
      context.pop();
    } else {
      Navigator.maybePop(context);
    }
  }

  SystemUiOverlayStyle _getSystemOverlayStyle(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        toolbarHeight + (bottom?.preferredSize.height ?? 0.0),
      );
}

// Specialized app bars for different screens
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? userName;
  final String? userStatus;
  final String? avatarUrl;
  final VoidCallback? onUserTap;
  final VoidCallback? onCallTap;
  final VoidCallback? onVideoCallTap;
  final VoidCallback? onMoreTap;
  final List<Widget>? extraActions;

  const ChatAppBar({
    super.key,
    this.userName,
    this.userStatus,
    this.avatarUrl,
    this.onUserTap,
    this.onCallTap,
    this.onVideoCallTap,
    this.onMoreTap,
    this.extraActions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppAppBar(
      titleWidget: GestureDetector(
        onTap: onUserTap,
        child: Row(
          children: [
            _buildAvatar(context),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    userName ?? 'Unknown User',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (userStatus != null)
                    Text(
                      userStatus!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      centerTitle: false,
      titleSpacing: 0,
      actions: [
        if (onCallTap != null)
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: onCallTap,
            tooltip: 'Voice call',
          ),
        if (onVideoCallTap != null)
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: onVideoCallTap,
            tooltip: 'Video call',
          ),
        ...?(extraActions),
        if (onMoreTap != null)
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: onMoreTap,
            tooltip: 'More options',
          ),
      ],
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.primaryContainer,
      ),
      child: avatarUrl != null && avatarUrl!.isNotEmpty
          ? ClipOval(
              child: Image.network(
                avatarUrl!,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildAvatarPlaceholder(theme),
              ),
            )
          : _buildAvatarPlaceholder(theme),
    );
  }

  Widget _buildAvatarPlaceholder(ThemeData theme) {
    final initials = userName?.isNotEmpty == true
        ? userName!.substring(0, 1).toUpperCase()
        : 'U';

    return Center(
      child: Text(
        initials,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class SearchAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String? hintText;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSearchCleared;
  final VoidCallback? onSearchClosed;
  final List<Widget>? actions;
  final bool autofocus;

  const SearchAppBar({
    super.key,
    this.hintText = 'Search...',
    this.onSearchChanged,
    this.onSearchCleared,
    this.onSearchClosed,
    this.actions,
    this.autofocus = true,
  });

  @override
  State<SearchAppBar> createState() => _SearchAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _SearchAppBarState extends State<SearchAppBar> {
  late TextEditingController _searchController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _focusNode = FocusNode();

    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
      });
    }

    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    widget.onSearchChanged?.call(_searchController.text);
  }

  void _clearSearch() {
    _searchController.clear();
    widget.onSearchCleared?.call();
  }

  void _closeSearch() {
    widget.onSearchClosed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppAppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _closeSearch,
      ),
      titleWidget: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        decoration: InputDecoration(
          hintText: widget.hintText,
          border: InputBorder.none,
          hintStyle: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        style: theme.textTheme.titleLarge,
        onSubmitted: widget.onSearchChanged,
      ),
      actions: [
        if (_searchController.text.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearSearch,
          ),
        ...?(widget.actions),
      ],
    );
  }
}

class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSettingsTap;
  final VoidCallback? onEditTap;
  final List<Widget>? extraActions;

  const ProfileAppBar({
    super.key,
    this.onSettingsTap,
    this.onEditTap,
    this.extraActions,
  });

  @override
  Widget build(BuildContext context) {
    return AppAppBar(
      title: 'Profile',
      actions: [
        if (onEditTap != null)
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: onEditTap,
            tooltip: 'Edit profile',
          ),
        ...?(extraActions),
        if (onSettingsTap != null)
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: onSettingsTap,
            tooltip: 'Settings',
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class FriendsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onAddFriendTap;
  final List<Widget>? extraActions;
  final int? pendingRequestsCount;

  const FriendsAppBar({
    super.key,
    this.onSearchTap,
    this.onAddFriendTap,
    this.extraActions,
    this.pendingRequestsCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppAppBar(
      title: 'Friends',
      actions: [
        if (onSearchTap != null)
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: onSearchTap,
            tooltip: 'Search friends',
          ),
        if (onAddFriendTap != null)
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: onAddFriendTap,
            tooltip: 'Add friend',
          ),
        ...?(extraActions),
        if (pendingRequestsCount != null && pendingRequestsCount! > 0)
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  // Navigate to friend requests
                },
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    pendingRequestsCount! > 9
                        ? '9+'
                        : pendingRequestsCount.toString(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onError,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
