import 'package:flutter/material.dart';

/// Grid base: **4px**.
///
/// Uso:
/// ```dart
/// Padding(
///   padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
/// );
/// BorderRadius.circular(AppRadius.card);
/// ```
abstract final class AppSpacing {
  AppSpacing._();

  // ---------------------------------------------------------------------------
  // Escala de espaçamento (grid 5px)
  // ---------------------------------------------------------------------------

  /// 5px — Gap ícone-texto, separadores mínimos.
  static const double xs = 5;

  /// 10px — Padding interno de chip, gap compacto.
  static const double sm = 10;

  /// 15px — Gap entre itens compactos, padding vertical de list tile.
  static const double md = 15;

  /// 18px — Padding de card, espaçamento padrão.
  static const double lg = 18;

  /// 20px — Padding horizontal de tela.
  static const double xl = 20;

  /// 25px — Gap entre seções do dashboard.
  static const double xxl = 25;

  /// 30px — Espaço após hero / header.
  static const double xxxl = 30;

  /// 40px — Espaço extra (ex: topo de modais).
  static const double xxxxl = 40;

  // ---------------------------------------------------------------------------
  // Atalhos semânticos
  // ---------------------------------------------------------------------------

  /// Padding horizontal padrão de tela: 20px.
  static const double screenPadding = xl;

  /// Padding interno de card: 16px.
  static const double cardPadding = lg;

  /// Gap entre seções: 24px.
  static const double sectionGap = xxl;

  // ---------------------------------------------------------------------------
  // EdgeInsets prontos
  // ---------------------------------------------------------------------------

  /// Padding horizontal de tela (left + right = 20px).
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: screenPadding,
  );

  /// Padding completo de tela: horizontal 20px, vertical 16px.
  static const EdgeInsets screenAll = EdgeInsets.symmetric(
    horizontal: screenPadding,
    vertical: lg,
  );

  /// Padding de card: todos os lados 16px.
  static const EdgeInsets cardAll = EdgeInsets.all(cardPadding);

  /// Padding de card: horizontal 16px, vertical 12px.
  static const EdgeInsets cardSymmetric = EdgeInsets.symmetric(
    horizontal: cardPadding,
    vertical: md,
  );

  /// Padding de chip: horizontal 12px, vertical 6px.
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: 6,
  );
}

// ---------------------------------------------------------------------------
// Raios de borda
// ---------------------------------------------------------------------------

/// Tokens de raio de borda do Finora.
abstract final class AppRadius {
  AppRadius._();

  /// 5px
  static const double xs = 5;

  /// 10px
  static const double sm = 10;

  /// 15px
  static const double md = 15;

  /// 18px
  static const double lg = 18;

  /// 25px — Bottom sheets.
  static const double xl = 25;

  /// 9999px — Pill / chip.
  static const double full = 9999;

  /// 16px — Cards.
  static const double card = 16;

  /// 12px — Botões e inputs.
  static const double button = 12;

  /// 12px — Inputs.
  static const double input = 12;

  /// 16px — FAB.
  static const double fab = 16;

  // ---------------------------------------------------------------------------
  // BorderRadius prontos
  // ---------------------------------------------------------------------------

  static BorderRadius get cardBorderRadius => BorderRadius.circular(card);

  static BorderRadius get buttonBorderRadius => BorderRadius.circular(button);

  static BorderRadius get inputBorderRadius => BorderRadius.circular(input);

  static BorderRadius get chipBorderRadius => BorderRadius.circular(full);

  static BorderRadius get fabBorderRadius => BorderRadius.circular(fab);

  /// Apenas cantos superiores — usado em bottom sheets (24px top).
  static const BorderRadius bottomSheetBorderRadius = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
  );
}

// ---------------------------------------------------------------------------
// Dimensões de componentes
// ---------------------------------------------------------------------------

/// Dimensões fixas de componentes do Finora.
abstract final class AppSizes {
  AppSizes._();

  // Bottom Navigation
  static const double bottomNavHeight = 55;
  static const double bottomNavIconSize = 25;
  static const double bottomNavFabSize = 56;
  static const double bottomNavFabElevation = 8;

  // Botões
  static const double buttonHeight = 50;
  static const double buttonHeightSm = 40;
  static const double buttonHeightLg = 52;

  // Input
  static const double inputHeight = 48;
  static const double inputHeightLg = 56; // Entrada Rápida

  // List items
  static const double listItemMinHeight = 72;
  static const double listItemIconSize = 40; // círculo do ícone de categoria

  // Chips
  static const double chipHeight = 32;

  // Ícones
  static const double iconSm = 16;
  static const double iconMd = 24;
  static const double iconLg = 32;

  // Progress bar
  static const double progressBarHeight = 8;

  // Touch targets (acessibilidade)
  static const double minTouchTarget = 44;
}
