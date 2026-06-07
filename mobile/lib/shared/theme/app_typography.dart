import 'package:flutter/material.dart';

/// Família principal: **Plus Jakarta Sans**.
/// Família mono: **JetBrains Mono** (para valores monetários quando necessário).
///
/// Uso:
/// ```dart
/// Text('R$ 1.234,56', style: AppTypography.amountStyle);
/// Text('Saldo', style: AppTypography.captionStyle);
/// ```
abstract final class AppTypography {
  // ---------------------------------------------------------------------------
  // Famílias
  // ---------------------------------------------------------------------------
  static const String fontFamily = 'PlusJakartaSans';
  static const String fontFamilyMono = 'JetBrainsMono';

  // ---------------------------------------------------------------------------
  // Font features
  // ---------------------------------------------------------------------------

  /// Tabular figures para valores monetários — garante alinhamento vertical
  /// em listas de transações.
  static const _tabular = [FontFeature.tabularFigures()];

  // ---------------------------------------------------------------------------
  // Estilos base (sem cor — cor aplicada pelo tema ou pelo widget)
  // ---------------------------------------------------------------------------

  /// 32px / 700 — Saldo hero no dashboard.
  static const TextStyle displayStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
    fontFeatures: _tabular,
  );

  /// 24px / 700 — Títulos de tela (AppBar, headers).
  static const TextStyle h1Style = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.3,
  );

  /// 20px / 600 — Títulos de seção.
  static const TextStyle h2Style = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.2,
  );

  /// 17px / 600 — Cabeçalhos de card.
  static const TextStyle h3Style = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// 15px / 400 — Texto corrido.
  static const TextStyle bodyStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// 15px / 500 — Labels de lista, descrições de transação.
  static const TextStyle bodyMediumStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  /// 13px / 400 — Datas, nomes de conta, metadados.
  static const TextStyle captionStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// 12px / 600 — Chips, badges, labels em uppercase.
  static const TextStyle labelStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.4,
  );

  /// 28px / 700 — Valores monetários principais (cards, detalhe).
  static const TextStyle amountStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.5,
    fontFeatures: _tabular,
  );

  /// 17px / 600 — Valores monetários em lista de transações.
  static const TextStyle amountSmStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: _tabular,
  );

  // ---------------------------------------------------------------------------
  // TextTheme completo para ThemeData
  // ---------------------------------------------------------------------------

  /// Monta o [TextTheme] do Material com os estilos do design system.
  ///
  /// Use em [ThemeData.textTheme] e [ThemeData.primaryTextTheme].
  static TextTheme buildTextTheme({required Color primaryColor}) => TextTheme(
    // Display
    displayLarge: displayStyle.copyWith(color: primaryColor),
    displayMedium: h1Style.copyWith(color: primaryColor),
    displaySmall: h2Style.copyWith(color: primaryColor),

    // Headline → H3
    headlineLarge: h2Style.copyWith(color: primaryColor),
    headlineMedium: h3Style.copyWith(color: primaryColor),
    headlineSmall: h3Style.copyWith(color: primaryColor),

    // Title → Body Medium
    titleLarge: bodyMediumStyle.copyWith(color: primaryColor),
    titleMedium: bodyMediumStyle.copyWith(color: primaryColor),
    titleSmall: captionStyle.copyWith(color: primaryColor),

    // Body
    bodyLarge: bodyStyle.copyWith(color: primaryColor),
    bodyMedium: bodyStyle.copyWith(color: primaryColor),
    bodySmall: captionStyle.copyWith(color: primaryColor),

    // Label
    labelLarge: labelStyle.copyWith(color: primaryColor),
    labelMedium: labelStyle.copyWith(color: primaryColor),
    labelSmall: labelStyle.copyWith(fontSize: 11, color: primaryColor),
  );
}
