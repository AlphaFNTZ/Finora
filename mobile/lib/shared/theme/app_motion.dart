import 'package:flutter/material.dart';

/// Uso:
/// ```dart
/// AnimatedContainer(
///   duration: AppMotion.normal,
///   curve:    AppMotion.standard,
/// );
/// ```
abstract final class AppMotion {
  AppMotion._();

  // ---------------------------------------------------------------------------
  // Durações
  // ---------------------------------------------------------------------------

  /// 100ms — Feedback tátil imediato (tecla da calculadora, ripple).
  static const Duration instant = Duration(milliseconds: 100);

  /// 150ms — Micro-interações (scale no tap de aba).
  static const Duration fast = Duration(milliseconds: 150);

  /// 250ms — Troca de aba, expansão de card, transições padrão.
  static const Duration normal = Duration(milliseconds: 250);

  /// 300ms — Bottom sheet slide-up, troca de tema.
  static const Duration medium = Duration(milliseconds: 300);

  /// 400ms — Salvar transação (checkmark), entrada de gráfico.
  static const Duration slow = Duration(milliseconds: 400);

  /// 600ms — Animação de contagem do saldo hero.
  static const Duration hero = Duration(milliseconds: 600);

  /// 1000ms — Pulso suave de orçamento estourado (loop).
  static const Duration pulse = Duration(milliseconds: 1000);

  // ---------------------------------------------------------------------------
  // Curvas
  // ---------------------------------------------------------------------------

  /// Curva padrão para a maioria das transições.
  static const Curve standard = Curves.easeInOutCubic;

  /// Curva de entrada — elementos que aparecem na tela.
  static const Curve enter = Curves.easeOutCubic;

  /// Curva de saída — elementos que saem da tela.
  static const Curve exit = Curves.easeInCubic;

  /// Curva elástica — feedback de sucesso (checkmark).
  static const Curve spring = Curves.elasticOut;
}
