import 'package:flutter/material.dart';

/// No **light mode**: sombras suaves em preto com baixa opacidade.
/// No **dark mode**: sombras mais intensas; cards preferem borda 1px ao invés
/// de sombra (ver [AppShadows.darkCardBorder]).
///
/// Uso:
/// ```dart
/// BoxDecoration(
///   boxShadow: isDark ? AppShadows.none : AppShadows.md,
/// );
/// ```
abstract final class AppShadows {
  AppShadows._();

  // ---------------------------------------------------------------------------
  // Light shadows
  // ---------------------------------------------------------------------------

  static const List<BoxShadow> none = [];

  /// Sombra leve — indicadores, chips elevados.
  static const List<BoxShadow> smLight = [
    BoxShadow(
      color: Color(0x0F0D0F14), // rgba(13,15,20, 0.06)
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
  ];

  /// Sombra média — cards no light theme.
  static const List<BoxShadow> mdLight = [
    BoxShadow(
      color: Color(0x140D0F14), // rgba(13,15,20, 0.08)
      offset: Offset(0, 4),
      blurRadius: 12,
      spreadRadius: 0,
    ),
  ];

  /// Sombra grande — FAB, modais no light theme.
  static const List<BoxShadow> lgLight = [
    BoxShadow(
      color: Color(0x1A0D0F14), // rgba(13,15,20, 0.10)
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Dark shadows
  // ---------------------------------------------------------------------------

  /// Sombra leve — dark mode.
  static const List<BoxShadow> smDark = [
    BoxShadow(
      color: Color(0x4D000000), // rgba(0,0,0, 0.30)
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
  ];

  /// Sombra média — dark mode.
  static const List<BoxShadow> mdDark = [
    BoxShadow(
      color: Color(0x66000000), // rgba(0,0,0, 0.40)
      offset: Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  /// Sombra grande — FAB, modais no dark mode.
  static const List<BoxShadow> lgDark = [
    BoxShadow(
      color: Color(0x80000000), // rgba(0,0,0, 0.50)
      offset: Offset(0, 8),
      blurRadius: 32,
      spreadRadius: 0,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Helpers contextuais
  // ---------------------------------------------------------------------------

  /// Retorna a sombra de card correta para o [brightness] atual.
  ///
  /// No dark mode, cards preferem borda ao invés de sombra —
  /// use [darkCardBorder] junto com sombra none.
  static List<BoxShadow> cardShadow(Brightness brightness) =>
      brightness == Brightness.dark ? none : mdLight;

  /// Retorna a sombra de FAB correta para o [brightness] atual.
  static List<BoxShadow> fabShadow(Brightness brightness) =>
      brightness == Brightness.dark ? lgDark : lgLight;

  /// Retorna a sombra de modal / bottom sheet correta para o [brightness].
  static List<BoxShadow> modalShadow(Brightness brightness) =>
      brightness == Brightness.dark ? lgDark : lgLight;

  // ---------------------------------------------------------------------------
  // Dark mode: borda 1px substituindo sombra em cards
  // ---------------------------------------------------------------------------

  /// Borda sutil 1px para cards no dark mode.
  /// ```dart
  /// BoxDecoration(
  ///   border: isDark ? AppShadows.darkCardBorder : null,
  ///   boxShadow: AppShadows.cardShadow(brightness),
  /// );
  /// ```
  static Border darkCardBorder(Color borderColor) =>
      Border.all(color: borderColor, width: 1);
}
