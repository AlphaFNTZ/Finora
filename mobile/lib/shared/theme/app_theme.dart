import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

export 'app_colors.dart';
export 'app_motion.dart';
export 'app_shadows.dart';
export 'app_spacing.dart';
export 'app_typography.dart';

abstract final class AppTheme {
  AppTheme._();

  // --- light theme ---
  static ThemeData light() {
    final colors = AppColors.light();
    return _build(colors: colors, brightness: Brightness.light);
  }

  // --- dark theme ---
  static ThemeData dark() {
    final colors = AppColors.dark();
    return _build(colors: colors, brightness: Brightness.dark);
  }

  // --- builder interno ---
  static ThemeData _build({
    required AppColorScheme colors,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;

    // --- material 3 ---
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.brandPrimary,
      onPrimary: colors.textInverse,
      primaryContainer: colors.brandPrimaryMuted,
      onPrimaryContainer: colors.brandPrimary,
      secondary: colors.brandSecondary,
      onSecondary: colors.textInverse,
      secondaryContainer: colors.brandPrimaryMuted,
      onSecondaryContainer: colors.brandPrimary,
      tertiary: colors.info,
      onTertiary: colors.textInverse,
      error: colors.expense,
      onError: colors.textInverse,
      errorContainer: colors.expenseMuted,
      onErrorContainer: colors.expense,
      surface: colors.backgroundSurface,
      onSurface: colors.textPrimary,
      surfaceContainerHighest: colors.backgroundMuted,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.borderDefault,
      outlineVariant: colors.borderStrong,
      shadow: isDark ? const Color(0xFF000000) : const Color(0xFF0D0F14),
      scrim: const Color(0xFF000000),
      inverseSurface: isDark ? colors.backgroundSurface : colors.backgroundBase,
      onInverseSurface: colors.textPrimary,
      inversePrimary: colors.brandPrimary,
    );

    final textTheme = AppTypography.buildTextTheme(
      primaryColor: colors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      primaryTextTheme: AppTypography.buildTextTheme(
        primaryColor: colors.textInverse,
      ),

      // -----------------------------------------------------------------------
      // Scaffold
      // -----------------------------------------------------------------------
      scaffoldBackgroundColor: colors.backgroundBase,

      // -----------------------------------------------------------------------
      // AppBar
      // -----------------------------------------------------------------------
      appBarTheme: AppBarTheme(
        backgroundColor: colors.backgroundSurface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.h2Style.copyWith(
          color: colors.textPrimary,
        ),
        iconTheme: IconThemeData(color: colors.textPrimary, size: 24),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),

      // -----------------------------------------------------------------------
      // Bottom Navigation Bar
      // -----------------------------------------------------------------------
      navigationBarTheme: NavigationBarThemeData(
        height: AppSizes.bottomNavHeight,
        backgroundColor: colors.backgroundSurface,
        indicatorColor: colors.brandPrimaryMuted,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colors.brandPrimary, size: 24);
          }
          return IconThemeData(color: colors.textTertiary, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTypography.labelStyle.copyWith(
              fontSize: 11,
              color: colors.brandPrimary,
            );
          }
          return AppTypography.labelStyle.copyWith(
            fontSize: 11,
            color: colors.textTertiary,
          );
        }),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),

      // -----------------------------------------------------------------------
      // Cards
      // -----------------------------------------------------------------------
      cardTheme: CardThemeData(
        color: colors.backgroundSurface,
        elevation: isDark ? 0 : 2,
        shadowColor: isDark ? Colors.transparent : const Color(0x140D0F14),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorderRadius,
          side: isDark
              ? BorderSide(color: colors.borderDefault, width: 1)
              : BorderSide.none,
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),

      // -----------------------------------------------------------------------
      // Botões
      // -----------------------------------------------------------------------
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.brandPrimary,
          foregroundColor: colors.textInverse,
          minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorderRadius,
          ),
          textStyle: AppTypography.bodyMediumStyle.copyWith(
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.brandPrimary,
          backgroundColor: colors.brandPrimaryMuted,
          minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorderRadius,
          ),
          side: BorderSide.none,
          textStyle: AppTypography.bodyMediumStyle.copyWith(
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.textSecondary,
          minimumSize: const Size(48, AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorderRadius,
          ),
          textStyle: AppTypography.bodyMediumStyle,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.brandPrimary,
          foregroundColor: colors.textInverse,
          minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorderRadius,
          ),
          textStyle: AppTypography.bodyMediumStyle.copyWith(
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        ),
      ),

      // -----------------------------------------------------------------------
      // FAB
      // -----------------------------------------------------------------------
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.brandPrimary,
        foregroundColor: colors.textInverse,
        elevation: isDark ? 4 : 3,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.fabBorderRadius),
        sizeConstraints: const BoxConstraints.tightFor(
          width: AppSizes.bottomNavFabSize,
          height: AppSizes.bottomNavFabSize,
        ),
        extendedPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),

      // -----------------------------------------------------------------------
      // Inputs
      // -----------------------------------------------------------------------
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.backgroundMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        constraints: const BoxConstraints(minHeight: AppSizes.inputHeight),
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide(color: colors.borderDefault, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide(color: colors.borderFocus, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide(color: colors.expense, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide(color: colors.expense, width: 2),
        ),
        hintStyle: AppTypography.bodyStyle.copyWith(color: colors.textTertiary),
        labelStyle: AppTypography.captionStyle.copyWith(
          color: colors.textSecondary,
        ),
        floatingLabelStyle: AppTypography.captionStyle.copyWith(
          color: colors.brandPrimary,
          fontWeight: FontWeight.w600,
        ),
        errorStyle: AppTypography.captionStyle.copyWith(color: colors.expense),
        prefixIconColor: colors.textTertiary,
        suffixIconColor: colors.textTertiary,
      ),

      // -----------------------------------------------------------------------
      // Chips
      // -----------------------------------------------------------------------
      chipTheme: ChipThemeData(
        backgroundColor: colors.backgroundMuted,
        selectedColor: colors.brandPrimaryMuted,
        labelStyle: AppTypography.labelStyle.copyWith(
          color: colors.textSecondary,
        ),
        secondaryLabelStyle: AppTypography.labelStyle.copyWith(
          color: colors.brandPrimary,
        ),
        padding: AppSpacing.chipPadding,
        shape: const StadiumBorder(),
        side: BorderSide.none,
        elevation: 0,
        pressElevation: 0,
        showCheckmark: false,
      ),

      // -----------------------------------------------------------------------
      // Divider
      // -----------------------------------------------------------------------
      dividerTheme: DividerThemeData(
        color: colors.borderDefault,
        thickness: 1,
        space: 0,
      ),

      // -----------------------------------------------------------------------
      // List Tile
      // -----------------------------------------------------------------------
      listTileTheme: ListTileThemeData(
        minVerticalPadding: AppSpacing.md,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        titleTextStyle: AppTypography.bodyMediumStyle.copyWith(
          color: colors.textPrimary,
        ),
        subtitleTextStyle: AppTypography.captionStyle.copyWith(
          color: colors.textSecondary,
        ),
        leadingAndTrailingTextStyle: AppTypography.amountSmStyle.copyWith(
          color: colors.textPrimary,
        ),
        tileColor: Colors.transparent,
        shape: const RoundedRectangleBorder(),
        iconColor: colors.textTertiary,
      ),

      // -----------------------------------------------------------------------
      // BottomSheet
      // -----------------------------------------------------------------------
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.backgroundElevated,
        modalBackgroundColor: colors.backgroundElevated,
        elevation: isDark ? 4 : 8,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.bottomSheetBorderRadius,
        ),
        clipBehavior: Clip.antiAlias,
        showDragHandle: true,
        dragHandleColor: colors.borderStrong,
        dragHandleSize: const Size(32, 4),
        modalBarrierColor: Colors.black54,
      ),

      // -----------------------------------------------------------------------
      // SnackBar
      // -----------------------------------------------------------------------
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? colors.backgroundElevated
            : colors.backgroundSurface,
        contentTextStyle: AppTypography.bodyMediumStyle.copyWith(
          color: colors.textPrimary,
        ),
        actionTextColor: colors.brandPrimary,
        elevation: 4,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorderRadius,
          side: isDark
              ? BorderSide(color: colors.borderDefault)
              : BorderSide.none,
        ),
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
      ),

      // -----------------------------------------------------------------------
      // Dialog
      // -----------------------------------------------------------------------
      dialogTheme: DialogThemeData(
        backgroundColor: colors.backgroundElevated,
        elevation: isDark ? 4 : 12,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardBorderRadius),
        titleTextStyle: AppTypography.h2Style.copyWith(
          color: colors.textPrimary,
        ),
        contentTextStyle: AppTypography.bodyStyle.copyWith(
          color: colors.textSecondary,
        ),
      ),

      // -----------------------------------------------------------------------
      // Switch
      // -----------------------------------------------------------------------
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.brandPrimary;
          return colors.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.brandPrimaryMuted;
          }
          return colors.backgroundMuted;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // -----------------------------------------------------------------------
      // Progress Indicator
      // -----------------------------------------------------------------------
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.brandPrimary,
        linearTrackColor: colors.backgroundMuted,
        linearMinHeight: AppSizes.progressBarHeight,
        circularTrackColor: colors.backgroundMuted,
        refreshBackgroundColor: colors.backgroundSurface,
      ),

      // -----------------------------------------------------------------------
      // Icon
      // -----------------------------------------------------------------------
      iconTheme: IconThemeData(
        color: colors.textSecondary,
        size: AppSizes.iconMd,
      ),

      primaryIconTheme: IconThemeData(
        color: colors.brandPrimary,
        size: AppSizes.iconMd,
      ),

      // -----------------------------------------------------------------------
      // Page transitions
      // -----------------------------------------------------------------------
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),

      // -----------------------------------------------------------------------
      // Misc
      // -----------------------------------------------------------------------
      splashFactory: InkRipple.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: colors.brandPrimaryMuted.withValues(alpha: 0.3),
      visualDensity: VisualDensity.standard,
    );
  }
}
