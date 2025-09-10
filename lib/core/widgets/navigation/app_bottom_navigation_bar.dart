import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';
import '../../router/app_router.dart';

class BottomNavItem {
  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final String route;
  final Color? color;
  final Color? activeColor;
  final int? badgeCount;

  const BottomNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    required this.route,
    this.color,
    this.activeColor,
    this.badgeCount,
  });
}

class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final List<BottomNavItem> items;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final Color? selectedIconColor;
  final Color? unselectedIconColor;
  final TextStyle? selectedLabelStyle;
  final TextStyle? unselectedLabelStyle;
  final double? elevation;
  final BottomNavigationBarType? type;
  final bool showLabels;
  final double iconSize;
  final double? selectedFontSize;
  final double? unselectedFontSize;
  final EdgeInsetsGeometry? padding;

  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.selectedIconColor,
    this.unselectedIconColor,
    this.selectedLabelStyle,
    this.unselectedLabelStyle,
    this.elevation,
    this.type,
    this.showLabels = true,
    this.iconSize = 24.0,
    this.selectedFontSize,
    this.unselectedFontSize,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Default colors based on theme
    final defaultBackgroundColor = backgroundColor ?? colorScheme.surface;
    final defaultSelectedColor = selectedItemColor ?? colorScheme.primary;
    final defaultUnselectedColor =
        unselectedItemColor ?? colorScheme.onSurface.withOpacity(0.6);
    final defaultSelectedIconColor = selectedIconColor ?? defaultSelectedColor;
    final defaultUnselectedIconColor =
        unselectedIconColor ?? defaultUnselectedColor;

    // Default text styles
    final defaultSelectedLabelStyle = selectedLabelStyle ??
        textTheme.bodySmall?.copyWith(
          color: defaultSelectedColor,
          fontWeight: FontWeight.w600,
          fontSize: selectedFontSize ?? 12.0,
        );
    final defaultUnselectedLabelStyle = unselectedLabelStyle ??
        textTheme.bodySmall?.copyWith(
          color: defaultUnselectedColor,
          fontSize: unselectedFontSize ?? 12.0,
        );

    final bottomNavItems = items.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final isSelected = index == currentIndex;

      return BottomNavigationBarItem(
        icon: _buildIcon(
          context,
          item,
          isSelected,
          defaultSelectedIconColor,
          defaultUnselectedIconColor,
        ),
        activeIcon: _buildIcon(
          context,
          item,
          true,
          defaultSelectedIconColor,
          defaultUnselectedIconColor,
        ),
        label: showLabels ? item.label : null,
        backgroundColor: defaultBackgroundColor,
      );
    }).toList();

    Widget bottomNav = BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: bottomNavItems,
      backgroundColor: defaultBackgroundColor,
      selectedItemColor: defaultSelectedColor,
      unselectedItemColor: defaultUnselectedColor,
      selectedIconTheme: IconThemeData(
        color: defaultSelectedIconColor,
        size: iconSize,
      ),
      unselectedIconTheme: IconThemeData(
        color: defaultUnselectedIconColor,
        size: iconSize,
      ),
      selectedLabelStyle: defaultSelectedLabelStyle,
      unselectedLabelStyle: defaultUnselectedLabelStyle,
      elevation: elevation ?? 8.0,
      type: type ??
          (items.length > 3
              ? BottomNavigationBarType.shifting
              : BottomNavigationBarType.fixed),
      showSelectedLabels: showLabels,
      showUnselectedLabels: showLabels,
    );

    if (padding != null) {
      bottomNav = Padding(
        padding: padding!,
        child: bottomNav,
      );
    }

    return bottomNav;
  }

  Widget _buildIcon(
    BuildContext context,
    BottomNavItem item,
    bool isSelected,
    Color selectedIconColor,
    Color unselectedIconColor,
  ) {
    final iconData =
        isSelected && item.activeIcon != null ? item.activeIcon! : item.icon;

    final iconColor = isSelected
        ? (item.activeColor ?? selectedIconColor)
        : (item.color ?? unselectedIconColor);

    Widget icon = Icon(
      iconData,
      color: iconColor,
      size: iconSize,
    );

    // Add badge if count is provided
    if (item.badgeCount != null && item.badgeCount! > 0) {
      icon = _buildIconWithBadge(context, icon, item.badgeCount!);
    }

    return icon;
  }

  Widget _buildIconWithBadge(BuildContext context, Widget icon, int count) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -6,
          top: -6,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: colorScheme.error,
              borderRadius: BorderRadius.circular(10),
            ),
            constraints: const BoxConstraints(
              minWidth: 16,
              minHeight: 16,
            ),
            child: Text(
              count > 99 ? '99+' : count.toString(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onError,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

// Default bottom navigation bar for the chat app
class ChatAppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final int? unreadChatsCount;
  final int? friendRequestsCount;

  const ChatAppBottomNavigationBar({
    super.key,
    required this.currentIndex,
    this.unreadChatsCount,
    this.friendRequestsCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppBottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) => _onItemTapped(context, index),
      items: [
        const BottomNavItem(
          label: 'Chats',
          icon: Icons.chat_bubble_outline,
          activeIcon: Icons.chat_bubble,
          route: AppRoutes.chatList,
        ),
        BottomNavItem(
          label: 'Friends',
          icon: Icons.people_outline,
          activeIcon: Icons.people,
          route: AppRoutes.friends,
          badgeCount: friendRequestsCount,
        ),
        const BottomNavItem(
          label: 'Profile',
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          route: AppRoutes.profile,
        ),
      ],
    );
  }

  void _onItemTapped(BuildContext context, int index) {
    final routes = [
      AppRoutes.chatList,
      AppRoutes.friends,
      AppRoutes.profile,
    ];

    if (index < routes.length && index != currentIndex) {
      context.go(routes[index]);
    }
  }
}

// Custom floating action button style bottom navigation
class FloatingBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final List<BottomNavItem> items;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;
  final double? elevation;

  const FloatingBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.borderRadius = 16.0,
    this.margin,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final defaultBackgroundColor = backgroundColor ?? colorScheme.surface;
    final defaultSelectedColor = selectedItemColor ?? colorScheme.primary;
    final defaultUnselectedColor =
        unselectedItemColor ?? colorScheme.onSurface.withOpacity(0.6);

    final defaultMargin = margin ?? const EdgeInsets.all(AppSpacing.m);

    return Container(
      margin: defaultMargin,
      decoration: BoxDecoration(
        color: defaultBackgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.1),
            blurRadius: elevation ?? 8.0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Row(
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelected = index == currentIndex;

            return Expanded(
              child: _buildFloatingNavItem(
                context,
                item,
                isSelected,
                index,
                defaultSelectedColor,
                defaultUnselectedColor,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFloatingNavItem(
    BuildContext context,
    BottomNavItem item,
    bool isSelected,
    int index,
    Color selectedColor,
    Color unselectedColor,
  ) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onTap?.call(index),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.m,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFloatingIcon(
                  context, item, isSelected, selectedColor, unselectedColor),
              const SizedBox(height: AppSpacing.xs),
              Text(
                item.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected ? selectedColor : unselectedColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingIcon(
    BuildContext context,
    BottomNavItem item,
    bool isSelected,
    Color selectedColor,
    Color unselectedColor,
  ) {
    final iconData =
        isSelected && item.activeIcon != null ? item.activeIcon! : item.icon;

    final iconColor = isSelected
        ? (item.activeColor ?? selectedColor)
        : (item.color ?? unselectedColor);

    Widget icon = Icon(
      iconData,
      color: iconColor,
      size: 24.0,
    );

    // Add badge if count is provided
    if (item.badgeCount != null && item.badgeCount! > 0) {
      icon = Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                item.badgeCount! > 9 ? '9+' : item.badgeCount.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    return icon;
  }
}

// Helper extension for route-based current index detection
extension BottomNavigationExtension on BuildContext {
  int getCurrentBottomNavIndex() {
    final location = GoRouterState.of(this).uri.path;

    if (location.startsWith('/chats')) {
      return 0;
    } else if (location.startsWith('/friends')) {
      return 1;
    } else if (location.startsWith('/profile')) {
      return 2;
    }

    return 0; // Default to chats
  }
}
