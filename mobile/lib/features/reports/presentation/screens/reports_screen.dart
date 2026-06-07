import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_motion.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../shared/widgets/header_custom.dart';
import '../../domain/entities/reports_entities.dart';
import '../../domain/usecases/get_reports_summary.dart';
import '../providers/reports_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    // Dispara o carregamento após o primeiro frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final provider = context.watch<ReportsProvider>();

    return Scaffold(
      backgroundColor: colors.backgroundBase,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- header ---
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                top: topPad + AppSpacing.lg,
                left: AppSpacing.screenPadding,
                right: AppSpacing.screenPadding,
                bottom: AppSpacing.lg,
              ),
              child: HeaderCustom(
                screen: 'reports',
                text: 'Relatórios',
                colors: colors,
                onButtonTap: () {},
              ),
            ),
          ),

          // --- filtros de período ---
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.screenHorizontal,
              child: Row(
                spacing: AppSpacing.sm,
                children: ReportsPeriod.values.map((p) {
                  return _PeriodChip(
                    label: p.label,
                    isSelected: provider.period == p,
                    colors: colors,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      provider.changePeriod(p);
                    },
                  );
                }).toList(),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),

          // --- conteúdo principal ---
          if (provider.isLoading)
            const SliverFillRemaining(child: Center(child: _LoadingIndicator()))
          else if (provider.hasError)
            SliverFillRemaining(
              child: _ErrorState(
                message: provider.errorMessage ?? 'Erro ao carregar dados.',
                onRetry: () => provider.load(),
                colors: colors,
              ),
            )
          else if (provider.hasData) ...[
            _buildPieSection(context, provider.summary!, colors),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            _buildBarSection(context, provider.summary!, colors),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            _buildComparisonSection(context, provider.summary!, colors),
            SliverToBoxAdapter(
              child: SizedBox(
                height: AppSizes.bottomNavHeight + bottomPad + AppSpacing.xxxxl,
              ),
            ),
          ] else
            // Estado vazio (sem transações no período)
            SliverFillRemaining(child: _EmptyState(colors: colors)),
        ],
      ),
    );
  }

  // --- seções ---
  Widget _buildPieSection(
    BuildContext context,
    ReportsSummaryEntity summary,
    AppColorScheme colors,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: AppSpacing.screenHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gastos por categoria',
              style: AppTypography.h3Style.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            summary.categorySlices.isEmpty
                ? _EmptyCard(label: 'Sem despesas no período.', colors: colors)
                : _PieCard(slices: summary.categorySlices, colors: colors),
          ],
        ),
      ),
    );
  }

  Widget _buildBarSection(
    BuildContext context,
    ReportsSummaryEntity summary,
    AppColorScheme colors,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: AppSpacing.screenHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Receita mensal',
              style: AppTypography.h3Style.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            summary.monthBars.isEmpty
                ? _EmptyCard(label: 'Sem dados no período.', colors: colors)
                : _BarChartCard(
                    bars: summary.monthBars,
                    maxValue: summary.maxBarValue,
                    colors: colors,
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonSection(
    BuildContext context,
    ReportsSummaryEntity summary,
    AppColorScheme colors,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: AppSpacing.screenHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Receita x Despesas',
              style: AppTypography.h3Style.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            _ComparisonCard(summary: summary.incomeExpense, colors: colors),
          ],
        ),
      ),
    );
  }
}

// --- PeriodChip ---
class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.enter,
        height: AppSizes.chipHeight,
        padding: AppSpacing.chipPadding,
        decoration: BoxDecoration(
          color: isSelected ? colors.brandPrimary : colors.backgroundSurface,
          borderRadius: AppRadius.buttonBorderRadius,
          border: Border.all(
            color: isSelected ? colors.brandPrimary : colors.borderDefault,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.fast,
            style: AppTypography.labelStyle.copyWith(
              color: isSelected ? colors.textInverse : colors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

// --- PieCard ---
class _PieCard extends StatelessWidget {
  const _PieCard({required this.slices, required this.colors});

  final List<CategorySliceEntity> slices;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardAll,
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: CustomPaint(painter: _PiePainter(slices: slices)),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: slices.take(6).map((s) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _parseColor(s.colorHex),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          s.categoryName,
                          style: AppTypography.captionStyle.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        '${(s.percentage * 100).toInt()}%',
                        style: AppTypography.labelStyle.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// --- PiePainter ---
class _PiePainter extends CustomPainter {
  const _PiePainter({required this.slices});

  final List<CategorySliceEntity> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    const strokeWidth = 22.0;
    final rect = Rect.fromCircle(
      center: center,
      radius: radius - strokeWidth / 2,
    );

    var startAngle = -math.pi / 2;
    const gap = 0.04;

    for (final slice in slices) {
      final sweep = slice.percentage * 2 * math.pi - gap;
      final paint = Paint()
        ..color = _parseColor(slice.colorHex)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += slice.percentage * 2 * math.pi;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.slices != slices;
}

// --- BarChartCard ---
class _BarChartCard extends StatelessWidget {
  const _BarChartCard({
    required this.bars,
    required this.maxValue,
    required this.colors,
  });

  final List<MonthBarEntity> bars;
  final double maxValue;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardAll,
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: SizedBox(
        height: 160,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: bars.map((bar) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: _BarColumn(bar: bar, maxValue: maxValue, colors: colors),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.bar,
    required this.maxValue,
    required this.colors,
  });

  final MonthBarEntity bar;
  final double maxValue;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: bar.normalizedIncome(maxValue),
              child: AnimatedContainer(
                duration: AppMotion.slow,
                curve: AppMotion.enter,
                decoration: BoxDecoration(
                  color: colors.brandPrimary,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          bar.monthLabel,
          style: AppTypography.captionStyle.copyWith(
            color: colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

// --- ComparisonCard ---
class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.summary, required this.colors});

  final IncomeExpenseSummaryEntity summary;
  final AppColorScheme colors;

  String _compact(double v) {
    if (v >= 1000) {
      final k = v / 1000;
      final s = k == k.roundToDouble()
          ? k.toInt().toString()
          : k.toStringAsFixed(1);
      return 'R\$ ${s}k';
    }
    return 'R\$ ${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final receitaFlex = (summary.incomePercentage * 100).round().clamp(1, 99);
    final despesaFlex = (summary.expensePercentage * 100).round().clamp(1, 99);

    return Container(
      padding: AppSpacing.cardAll,
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox(
              height: 120,
              child: Row(
                children: [
                  Expanded(
                    flex: receitaFlex,
                    child: Container(color: colors.income),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: despesaFlex,
                    child: Container(color: colors.expense),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _ComparisonLegend(
                label: 'Receitas',
                value: _compact(summary.totalIncome),
                color: colors.income,
                colors: colors,
              ),
              const SizedBox(width: AppSpacing.md),
              _ComparisonLegend(
                label: 'Despesas',
                value: _compact(summary.totalExpense),
                color: colors.expense,
                colors: colors,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComparisonLegend extends StatelessWidget {
  const _ComparisonLegend({
    required this.label,
    required this.value,
    required this.color,
    required this.colors,
  });

  final String label;
  final String value;
  final Color color;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              '$label · $value',
              style: AppTypography.captionStyle.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- LoadingIndicator ---
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return CircularProgressIndicator(
      strokeWidth: 2,
      color: colors.brandPrimary,
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
    required this.colors,
  });

  final String message;
  final VoidCallback onRetry;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenHorizontal,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 40, color: colors.textTertiary),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyStyle.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: colors.brandPrimaryMuted,
                  borderRadius: AppRadius.buttonBorderRadius,
                ),
                child: Text(
                  'Tentar novamente',
                  style: AppTypography.bodyMediumStyle.copyWith(
                    color: colors.brandPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.colors});

  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bar_chart_rounded, size: 40, color: colors.textTertiary),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Nenhuma movimentação\nneste período.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyStyle.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.label, required this.colors});

  final String label;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      alignment: Alignment.center,
      padding: AppSpacing.cardAll,
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: Text(
        label,
        style: AppTypography.captionStyle.copyWith(color: colors.textTertiary),
      ),
    );
  }
}

//TODO: Retirar esse helper de dentro da tela
Color _parseColor(String hex) {
  final sanitized = hex.replaceFirst('#', '');
  return Color(int.parse('FF$sanitized', radix: 16));
}
