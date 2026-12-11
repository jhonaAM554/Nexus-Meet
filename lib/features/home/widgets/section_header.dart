import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final String actionText;

  const SectionHeader({
    super.key,
    required this.title,
    this.onPressed,
    this.actionText = 'Ver todos',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,

      children: [
        Text(
          title,

          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        if (onPressed != null)
          TextButton(
            onPressed: onPressed,

            child: Text(
              actionText,

              style: TextStyle(
                color: theme.colorScheme.primary,

                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}