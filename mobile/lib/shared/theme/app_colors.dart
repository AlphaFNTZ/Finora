import 'package:flutter/material.dart';

/// Uso:
/// ```dart
/// final colors = AppColors.of(context);
/// Container(color: colors.backgroundBase);
/// ```
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Light palette (raw)
  // ---------------------------------------------------------------------------
  static const _lightBackgroundBase = Color(0xFFF4F5F9);
  static const _lightBackgroundSurface = Color(0xFFFFFFFF);
  static const _lightBackgroundElevated = Color(0xFFFFFFFF);
  static const _lightBackgroundMuted = Color(0xFFEEF0F6);

  static const _lightTextPrimary = Color(0xFF0D0F14);
  static const _lightTextSecondary = Color(0xFF5C6370);
  static const _lightTextTertiary = Color(0xFF9AA3B2);
  static const _lightTextInverse = Color(0xFFFFFFFF);

  static const _lightBrandPrimary = Color(0xFF5E4AE3);
  static const _lightBrandPrimaryHover = Color(0xFF4F3DD4);
  static const _lightBrandPrimaryMuted = Color(0xFFEEEBFF);
  static const _lightBrandSecondary = Color(0xFF0EA5A4);

  static const _lightIncome = Color(0xFF0D9F6E);
  static const _lightIncomeMuted = Color(0xFFE6F7F0);
  static const _lightExpense = Color(0xFFE03E3E);
  static const _lightExpenseMuted = Color(0xFFFDECEC);
  static const _lightTransfer = Color(0xFF3B82F6);
  static const _lightTransferMuted = Color(0xFFEBF3FF);
  static const _lightWarning = Color(0xFFD97706);
  static const _lightWarningMuted = Color(0xFFFEF3C7);
  static const _lightSuccess = Color(0xFF0D9F6E);
  static const _lightInfo = Color(0xFF3B82F6);

  static const _lightBorderDefault = Color(0xFFE4E7EF);
  static const _lightBorderStrong = Color(0xFFC8CDD8);
  static const _lightBorderFocus = Color(0xFF5E4AE3);

  // ---------------------------------------------------------------------------
  // Dark palette (raw)
  // ---------------------------------------------------------------------------
  static const _darkBackgroundBase = Color(0xFF08090D);
  static const _darkBackgroundSurface = Color(0xFF12141C);
  static const _darkBackgroundElevated = Color(0xFF1A1D28);
  static const _darkBackgroundMuted = Color(0xFF222633);

  static const _darkTextPrimary = Color(0xFFF4F5F8);
  static const _darkTextSecondary = Color(0xFF9AA3B2);
  static const _darkTextTertiary = Color(0xFF6B7280);

  static const _darkBrandPrimary = Color(0xFF8B7CFF);
  static const _darkBrandPrimaryHover = Color(0xFF9D90FF);
  static const _darkBrandPrimaryMuted = Color(0xFF2A2540);
  static const _darkBrandSecondary = Color(0xFF2DD4BF);

  static const _darkIncome = Color(0xFF34D399);
  static const _darkIncomeMuted = Color(0xFF132A22);
  static const _darkExpense = Color(0xFFF87171);
  static const _darkExpenseMuted = Color(0xFF2A1515);
  static const _darkTransfer = Color(0xFF60A5FA);
  static const _darkTransferMuted = Color(0xFF152238);
  static const _darkWarning = Color(0xFFFBBF24);
  static const _darkWarningMuted = Color(0xFF2A2410);
  static const _darkSuccess = Color(0xFF34D399);
  static const _darkInfo = Color(0xFF60A5FA);

  static const _darkBorderDefault = Color(0xFF2A2F3D);
  static const _darkBorderStrong = Color(0xFF3D4455);
  static const _darkBorderFocus = Color(0xFF8B7CFF);

  // ---------------------------------------------------------------------------
  // Chart palettes
  // ---------------------------------------------------------------------------
  static const lightChartColors = [
    Color(0xFF5E4AE3),
    Color(0xFF0EA5A4),
    Color(0xFFF59E0B),
    Color(0xFFE03E3E),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF64748B),
  ];

  static const darkChartColors = [
    Color(0xFF8B7CFF),
    Color(0xFF2DD4BF),
    Color(0xFFFBBF24),
    Color(0xFFF87171),
    Color(0xFF60A5FA),
    Color(0xFFA78BFA),
    Color(0xFFF472B6),
    Color(0xFF94A3B8),
  ];

  // ---------------------------------------------------------------------------
  // Scheme factories
  // ---------------------------------------------------------------------------
  static AppColorScheme light() => const AppColorScheme._(
    backgroundBase: _lightBackgroundBase,
    backgroundSurface: _lightBackgroundSurface,
    backgroundElevated: _lightBackgroundElevated,
    backgroundMuted: _lightBackgroundMuted,
    textPrimary: _lightTextPrimary,
    textSecondary: _lightTextSecondary,
    textTertiary: _lightTextTertiary,
    textInverse: _lightTextInverse,
    brandPrimary: _lightBrandPrimary,
    brandPrimaryHover: _lightBrandPrimaryHover,
    brandPrimaryMuted: _lightBrandPrimaryMuted,
    brandSecondary: _lightBrandSecondary,
    income: _lightIncome,
    incomeMuted: _lightIncomeMuted,
    expense: _lightExpense,
    expenseMuted: _lightExpenseMuted,
    transfer: _lightTransfer,
    transferMuted: _lightTransferMuted,
    warning: _lightWarning,
    warningMuted: _lightWarningMuted,
    success: _lightSuccess,
    info: _lightInfo,
    borderDefault: _lightBorderDefault,
    borderStrong: _lightBorderStrong,
    borderFocus: _lightBorderFocus,
    chartColors: lightChartColors,
  );

  static AppColorScheme dark() => const AppColorScheme._(
    backgroundBase: _darkBackgroundBase,
    backgroundSurface: _darkBackgroundSurface,
    backgroundElevated: _darkBackgroundElevated,
    backgroundMuted: _darkBackgroundMuted,
    textPrimary: _darkTextPrimary,
    textSecondary: _darkTextSecondary,
    textTertiary: _darkTextTertiary,
    textInverse: _darkTextPrimary,
    brandPrimary: _darkBrandPrimary,
    brandPrimaryHover: _darkBrandPrimaryHover,
    brandPrimaryMuted: _darkBrandPrimaryMuted,
    brandSecondary: _darkBrandSecondary,
    income: _darkIncome,
    incomeMuted: _darkIncomeMuted,
    expense: _darkExpense,
    expenseMuted: _darkExpenseMuted,
    transfer: _darkTransfer,
    transferMuted: _darkTransferMuted,
    warning: _darkWarning,
    warningMuted: _darkWarningMuted,
    success: _darkSuccess,
    info: _darkInfo,
    borderDefault: _darkBorderDefault,
    borderStrong: _darkBorderStrong,
    borderFocus: _darkBorderFocus,
    chartColors: darkChartColors,
  );

  /// Atalho para obter o [AppColorScheme] a partir do contexto.
  static AppColorScheme of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? dark() : light();
  }
}

// ---------------------------------------------------------------------------
// AppColorScheme — objeto imutável com todos os tokens resolvidos
// ---------------------------------------------------------------------------
final class AppColorScheme {
  const AppColorScheme._({
    required this.backgroundBase,
    required this.backgroundSurface,
    required this.backgroundElevated,
    required this.backgroundMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textInverse,
    required this.brandPrimary,
    required this.brandPrimaryHover,
    required this.brandPrimaryMuted,
    required this.brandSecondary,
    required this.income,
    required this.incomeMuted,
    required this.expense,
    required this.expenseMuted,
    required this.transfer,
    required this.transferMuted,
    required this.warning,
    required this.warningMuted,
    required this.success,
    required this.info,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderFocus,
    required this.chartColors,
  });

  // Background
  final Color backgroundBase;
  final Color backgroundSurface;
  final Color backgroundElevated;
  final Color backgroundMuted;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textInverse;

  // Brand
  final Color brandPrimary;
  final Color brandPrimaryHover;
  final Color brandPrimaryMuted;
  final Color brandSecondary;

  // Semantic
  final Color income;
  final Color incomeMuted;
  final Color expense;
  final Color expenseMuted;
  final Color transfer;
  final Color transferMuted;
  final Color warning;
  final Color warningMuted;
  final Color success;
  final Color info;

  // Border
  final Color borderDefault;
  final Color borderStrong;
  final Color borderFocus;

  // Chart
  final List<Color> chartColors;

  /// Retorna a cor semântica de acordo com o tipo de transação.
  Color semanticColor(TransactionType type) => switch (type) {
    TransactionType.income => income,
    TransactionType.expense => expense,
    TransactionType.transfer => transfer,
  };

  /// Retorna a cor de fundo muted de acordo com o tipo de transação.
  Color semanticMutedColor(TransactionType type) => switch (type) {
    TransactionType.income => incomeMuted,
    TransactionType.expense => expenseMuted,
    TransactionType.transfer => transferMuted,
  };
}

/// Tipos de transação para uso nos helpers semânticos.
enum TransactionType { income, expense, transfer }
