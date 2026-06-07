/// Importe apenas este arquivo onde precisar usar tokens ou o ThemeData:
///
/// ```dart
/// import 'package:finora/shared/theme/theme.dart';
///
/// // Acesso ao ThemeData
/// MaterialApp(
///   theme:     AppTheme.light(),
///   darkTheme: AppTheme.dark(),
/// );
///
/// // Tokens de cor
/// final colors = AppColors.of(context);
///
/// // Tokens de tipografia
/// Text('Saldo', style: AppTypography.h2Style);
///
/// // Tokens de espaçamento e raio
/// Padding(padding: AppSpacing.screenHorizontal);
/// BorderRadius.circular(AppRadius.card);
///
/// // Tokens de sombra
/// BoxDecoration(boxShadow: AppShadows.cardShadow(brightness));
///
/// // Tokens de animação
/// AnimatedContainer(duration: AppMotion.normal, curve: AppMotion.standard);
/// ```
library;

export 'app_colors.dart';
export 'app_motion.dart';
export 'app_shadows.dart';
export 'app_spacing.dart';
export 'app_theme.dart' show AppTheme;
export 'app_typography.dart';
