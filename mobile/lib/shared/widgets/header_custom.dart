import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

//TODO: Trazer o uso de todos os headers para esse widget

class HeaderCustom extends StatelessWidget {
  const HeaderCustom({
    super.key,
    required this.screen,
    required this.text,
    required this.colors,
    required this.onButtonTap,
  });
  final String screen;
  final AppColorScheme colors;
  final VoidCallback onButtonTap;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppTypography.h1Style.copyWith(color: colors.textPrimary),
          ),
        ),
        if (screen == 'home') ...[
          _IconButton(
            icon: Icons.settings_outlined,
            colors: colors,
            onTap: onButtonTap,
          ),
        ] else ...[
          const SizedBox(height: 40),
        ],
      ],
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colors.backgroundSurface,
          borderRadius: AppRadius.buttonBorderRadius,
          border: Border.all(color: colors.borderDefault),
        ),
        child: Icon(icon, size: 20, color: colors.textSecondary),
      ),
    );
  }
}
