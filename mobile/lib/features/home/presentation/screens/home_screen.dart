import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/services/currency_formatter_service.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../shared/widgets/header_custom.dart';
import '../../../app_shell/domain/enums/app_shell_tabs.dart';
import '../../../app_shell/presentation/screens/app_shell_screen.dart';
import '../../../settings/presentation/provider/settings_provider.dart';
import '../../../settings/presentation/screen/settings_screen.dart';
import '../../../settings/presentation/screen/user_name_bottom_sheet.dart';
import '../../../transactions/domain/entities/transactions_entity.dart';
import '../../../transactions/domain/mapper/category_icons_mapper.dart';
import '../../../transactions/presentation/controllers/transaction_controller.dart';
import '../../../transactions_details/presentation/screens/transactions_details_screen.dart';

// --- DashboardScreen ---
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionController>().load();
      final settings = context.read<SettingsProvider>();
      if (settings.loaded && settings.userName == null) {
        showUserNameBottomSheet(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final controller = context.watch<TransactionController>();

    // Exibe loading apenas na primeira carga (lista vazia + carregando)
    if (controller.isLoading && controller.transactions.isEmpty) {
      return Scaffold(
        backgroundColor: colors.backgroundBase,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final s = controller.summary;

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
                screen: 'home',
                text: context.watch<SettingsProvider>().userName != null
                    ? 'Olá, ${context.watch<SettingsProvider>().userName}'
                    : 'Olá, usuário',
                colors: colors,
                onButtonTap: () {
                  HapticFeedback.lightImpact();
                  pushSettings(context);
                },
              ),
            ),
          ),

          // --- card de saldo atual ---
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.screenHorizontal,
              child: _SaldoCard(
                saldo: s.balance,
                receitas: s.monthIncome,
                despesas: s.monthExpense,
                economia: s.monthSavings,
                colors: colors,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

          // --- card de comparação ---
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.screenHorizontal,
              child: _ResumoRow(
                mesAnteriorPct: s.previousMonthBalanceChangePct,
                economiaMesPct: s.savingsRatePct,
                metaPct: 30.0,
                colors: colors,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

          // --- card de gastos por período ---
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.screenHorizontal,
              child: _PeriodoRow(
                hoje: s.todayExpense,
                semana: s.weekExpense,
                mes: s.monthExpenseTotal,
                colors: colors,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),

          // --- header da lista de movimentações ---
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.screenHorizontal,
              child: _MovimentacoesHeader(colors: colors),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

          // --- lista de transações recentes ---
          _TransactionList(transactions: s.recentTransactions, colors: colors),

          SliverToBoxAdapter(
            child: SizedBox(
              height: AppSizes.bottomNavHeight + bottomPad + AppSpacing.lg,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Saldo Card ---
class _SaldoCard extends StatelessWidget {
  const _SaldoCard({
    required this.saldo,
    required this.receitas,
    required this.despesas,
    required this.economia,
    required this.colors,
  });

  final double saldo;
  final double receitas;
  final double despesas;
  final double economia;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.brandPrimary,
        borderRadius: AppRadius.cardBorderRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saldo atual',
            style: AppTypography.captionStyle.copyWith(
              color: colors.textInverse,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            // formatCurrency(saldo),
            CurrencyFormatter.full(saldo),
            style: AppTypography.displayStyle.copyWith(
              color: colors.textInverse,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _SaldoStatItem(
                  label: 'Receitas',
                  value: receitas,
                  colors: colors,
                ),
              ),
              Expanded(
                child: _SaldoStatItem(
                  label: 'Despesas',
                  value: despesas,
                  colors: colors,
                ),
              ),
              Expanded(
                child: _SaldoStatItem(
                  label: 'Economia',
                  value: economia,
                  colors: colors,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SaldoStatItem extends StatelessWidget {
  const _SaldoStatItem({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final double value;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.captionStyle.copyWith(color: colors.textInverse),
        ),
        const SizedBox(height: 2),
        Text(
          CurrencyFormatter.compact(value),
          style: AppTypography.labelStyle.copyWith(
            fontSize: 13,
            color: colors.textInverse,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// --- Resumo Row ---
class _ResumoRow extends StatelessWidget {
  const _ResumoRow({
    required this.mesAnteriorPct,
    required this.economiaMesPct,
    required this.metaPct,
    required this.colors,
  });

  final double mesAnteriorPct;
  final double economiaMesPct;
  final double metaPct;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final mesSign = mesAnteriorPct >= 0 ? '+' : '';
    return Row(
      children: [
        Expanded(
          child: _ResumoCard(
            topLabel: 'Mês anterior',
            mainValue: '$mesSign${mesAnteriorPct.toStringAsFixed(1)}%',
            bottomLabel: mesAnteriorPct >= 0 ? '↑ Patrimônio' : '↓ Patrimônio',
            colors: colors,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _ResumoCard(
            topLabel: 'Economia do mês',
            mainValue: '${economiaMesPct.toStringAsFixed(1)}%',
            bottomLabel: '↑ Meta ${metaPct.toStringAsFixed(0)}%',
            colors: colors,
          ),
        ),
      ],
    );
  }
}

class _ResumoCard extends StatelessWidget {
  const _ResumoCard({
    required this.topLabel,
    required this.mainValue,
    required this.bottomLabel,
    required this.colors,
  });

  final String topLabel;
  final String mainValue;
  final String bottomLabel;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardSymmetric,
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            topLabel,
            style: AppTypography.captionStyle.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(mainValue, style: AppTypography.h2Style),
          const SizedBox(height: AppSpacing.xs),
          Text(
            bottomLabel,
            style: AppTypography.captionStyle.copyWith(color: colors.income),
          ),
        ],
      ),
    );
  }
}

// --- Periodo Row ---
class _PeriodoRow extends StatelessWidget {
  const _PeriodoRow({
    required this.hoje,
    required this.semana,
    required this.mes,
    required this.colors,
  });

  final double hoje;
  final double semana;
  final double mes;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PeriodoCard(label: 'Hoje', value: hoje, colors: colors),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _PeriodoCard(label: 'Semana', value: semana, colors: colors),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _PeriodoCard(label: 'Mês', value: mes, colors: colors),
        ),
      ],
    );
  }
}

class _PeriodoCard extends StatelessWidget {
  const _PeriodoCard({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final double value;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTypography.captionStyle.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            CurrencyFormatter.compact(value),
            style: AppTypography.amountSmStyle.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Movimentacoes Header ---
class _MovimentacoesHeader extends StatelessWidget {
  const _MovimentacoesHeader({required this.colors});

  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Últimas movimentações',
            style: AppTypography.h3Style.copyWith(color: colors.textPrimary),
          ),
        ),
        GestureDetector(
          onTap: () => AppShell.of(context).goTo(AppTab.transactions),
          child: Text(
            'Todas',
            style: AppTypography.bodyMediumStyle.copyWith(
              color: colors.brandPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// --- Transaction List ---
class _TransactionList extends StatelessWidget {
  const _TransactionList({required this.transactions, required this.colors});

  final List<TransactionEntity> transactions;
  final AppColorScheme colors;

  String _groupLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);

    if (d == today) return 'HOJE';
    if (d == today.subtract(const Duration(days: 1))) return 'ONTEM';

    const months = [
      '',
      'JAN',
      'FEV',
      'MAR',
      'ABR',
      'MAI',
      'JUN',
      'JUL',
      'AGO',
      'SET',
      'OUT',
      'NOV',
      'DEZ',
    ];
    return '${date.day} ${months[date.month]}';
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: AppSpacing.screenHorizontal,
          child: Center(
            child: Text(
              'Nenhuma movimentação ainda.',
              style: AppTypography.bodyStyle.copyWith(
                color: colors.textTertiary,
              ),
            ),
          ),
        ),
      );
    }

    // agrupa por label de data
    final grouped = <String, List<TransactionEntity>>{};
    for (final t in transactions) {
      final label = _groupLabel(t.date);
      grouped.putIfAbsent(label, () => []).add(t);
    }

    final groups = grouped.entries.toList();

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final group = groups[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.screenPadding,
                right: AppSpacing.screenPadding,
                bottom: AppSpacing.sm,
              ),
              child: Text(
                group.key,
                style: AppTypography.labelStyle.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ),
            ...group.value.map((t) => _TransactionItem(t: t, colors: colors)),
            const SizedBox(height: AppSpacing.md),
          ],
        );
      }, childCount: groups.length),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  const _TransactionItem({required this.t, required this.colors});

  final TransactionEntity t;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final isIncome = t.type == 'income';
    final isTransfer = t.type == 'transfer';

    final amountColor = isTransfer
        ? colors.transfer
        : isIncome
        ? colors.income
        : colors.expense;
    final iconBg = isTransfer
        ? colors.transferMuted
        : isIncome
        ? colors.incomeMuted
        : colors.expenseMuted;

    final prefix = isIncome
        ? '+'
        : isTransfer
        ? ''
        : '-';
    final amountText = '$prefix${CurrencyFormatter.full(t.amount)}';

    return InkWell(
      onTap: () => {
        HapticFeedback.lightImpact(),
        pushTransactionDetail(
          context,
          TransactionDetail(
            id: t.id,
            title: t.title,
            amount: t.amount,
            type: t.type == 'income'
                ? TransactionDetailType.receita
                : t.type == 'transfer'
                ? TransactionDetailType.transferencia
                : TransactionDetailType.despesa,
            category: t.category.name,
            categoryIcon: t.category.icon,
            date: t.date,
            paymentMethod: t.paymentMethod,
            notes: t.notes,
          ),
        ),
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            // --- icone ---
            Container(
              width: AppSizes.listItemIconSize,
              height: AppSizes.listItemIconSize,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                CategoryIcons.fromName(t.title),
                size: 20,
                color: amountColor,
              ),
            ),

            const SizedBox(width: AppSpacing.md),

            // --- descrição ---
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.title,
                    style: AppTypography.bodyMediumStyle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.category.name,
                    style: AppTypography.captionStyle.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // --- valor ---
            Text(
              amountText,
              style: AppTypography.amountSmStyle.copyWith(color: amountColor),
            ),
          ],
        ),
      ),
    );
  }
}
