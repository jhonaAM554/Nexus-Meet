import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  final bool showMenu;

  final bool showNotifications;

  final VoidCallback? onMenuPressed;

  final VoidCallback? onNotificationsPressed;

  const AppHeader({
    super.key,
    required this.title,
    this.showMenu = true,
    this.showNotifications = true,
    this.onMenuPressed,
    this.onNotificationsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return AppBar(
      elevation: 0,

      backgroundColor: colors.surface,

      surfaceTintColor: Colors.transparent,

      centerTitle: true,

      leading: showMenu
          ? IconButton(
              icon: Icon(Icons.menu, color: colors.onSurface),

              onPressed: onMenuPressed,
            )
          : null,

      title: Text(
        title,

        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,

          color: colors.onSurface,
        ),
      ),

      actions: [
        if (showNotifications)
          IconButton(
            icon: Icon(
              Icons.notifications_none_outlined,

              color: colors.onSurface,
            ),

            onPressed: onNotificationsPressed,
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
