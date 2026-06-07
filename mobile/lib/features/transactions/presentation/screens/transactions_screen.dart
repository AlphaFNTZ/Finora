import 'package:finora/features/transactions/domain/mapper/category_icons_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_motion.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../shared/widgets/header_custom.dart';
import '../../../transactions/domain/entities/transactions_entity.dart';
import '../../../transactions/presentation/controllers/transaction_controller.dart';
import '../../../transactions_details/presentation/screens/transactions_details_screen.dart';

//TODO: Retirar esse enum de dentro da tela
enum _FilterType { todas, receitas, despesas }

extension _FilterTypeX on _FilterType {
  String get label => switch (this) {
    _FilterType.todas => 'Todas',
    _FilterType.receitas => 'Receitas',
    _FilterType.despesas => 'Despesas',
  };
}

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _FilterType _filter = _FilterType.todas;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  List<TransactionEntity> get _filtered {
    final controller = context.read<TransactionController>();
    var list = controller.transactions;

    list = switch (_filter) {
      _FilterType.todas => list,
      _FilterType.receitas => list.where((t) => t.type == 'income').toList(),
      _FilterType.despesas => list.where((t) => t.type == 'expense').toList(),
    };

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (t) =>
                t.title.toLowerCase().contains(q) ||
                t.category.name.toLowerCase().contains(q),
          )
          .toList();
    }

    return list;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionController>().load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final controller = context.watch<TransactionController>();

    if (controller.isLoading && controller.transactions.isEmpty) {
      return Scaffold(
        backgroundColor: colors.backgroundBase,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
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
                  screen: 'transactions',
                  text: 'Movimentações',
                  colors: colors,
                  onButtonTap: () {},
                ),
              ),
            ),

            // --- campo de busca ---
            SliverToBoxAdapter(
              child: Padding(
                padding: AppSpacing.screenHorizontal,
                child: _SearchField(
                  controller: _searchController,
                  colors: colors,
                  onChanged: (q) => setState(() => _searchQuery = q),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

            // --- filtros de tipo ---
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.screenHorizontal,
                child: Row(
                  spacing: AppSpacing.sm,
                  children: _FilterType.values.map((f) {
                    return _FilterChip(
                      label: f.label,
                      isSelected: _filter == f,
                      colors: colors,
                      onTap: () => {
                        HapticFeedback.lightImpact(),
                        setState(() => _filter = f),
                      },
                    );
                  }).toList(),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),

            // --- lista agrupada ---
            _TransactionSliver(transactions: _filtered, colors: colors),

            SliverToBoxAdapter(
              child: SizedBox(
                height: AppSizes.bottomNavHeight + bottomPad + AppSpacing.lg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- SearchField ---
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.colors,
    required this.onChanged,
  });

  final TextEditingController controller;
  final AppColorScheme colors;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onTap: () => HapticFeedback.lightImpact(),
      style: AppTypography.bodyStyle.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Buscar descrição, categoria...',
        hintStyle: AppTypography.bodyStyle.copyWith(color: colors.textTertiary),
        filled: true,
        fillColor: colors.backgroundSurface,
        prefixIcon: Icon(Icons.search_rounded, color: colors.textTertiary),
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide(color: colors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide(color: colors.borderDefault),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorderRadius,
          borderSide: BorderSide(color: colors.borderFocus, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
      ),
    );
  }
}

// --- FilterChip ---
class _FilterChip extends StatelessWidget {
  const _FilterChip({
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

// --- TransactionSliver ---
class _TransactionSliver extends StatelessWidget {
  const _TransactionSliver({required this.transactions, required this.colors});

  final List<TransactionEntity> transactions;
  final AppColorScheme colors;

  String _groupLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);

    const months = [
      '',
      'JANEIRO',
      'FEVEREIRO',
      'MARÇO',
      'ABRIL',
      'MAIO',
      'JUNHO',
      'JULHO',
      'AGOSTO',
      'SETEMBRO',
      'OUTUBRO',
      'NOVEMBRO',
      'DEZEMBRO',
    ];

    if (d == today) return 'HOJE, ${date.day} DE ${months[date.month]}';
    if (d == today.subtract(const Duration(days: 1))) {
      return 'ONTEM, ${date.day} DE ${months[date.month]}';
    }
    return '${date.day} DE ${months[date.month]}';
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_outlined, size: 48, color: colors.textTertiary),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Nenhuma movimentação encontrada',
                style: AppTypography.bodyStyle.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Agrupar por label de data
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

// --- TransactionItem ---
class _TransactionItem extends StatelessWidget {
  const _TransactionItem({required this.t, required this.colors});

  final TransactionEntity t;
  final AppColorScheme colors;

  Color _amountColor(AppColorScheme c) => switch (t.type) {
    'income' => c.income,
    'transfer' => c.transfer,
    _ => c.expense,
  };

  Color _iconBg(AppColorScheme c) => switch (t.type) {
    'income' => c.incomeMuted,
    'transfer' => c.transferMuted,
    _ => c.expenseMuted,
  };

  String get _amountText {
    final formatted = 'R\$ ${t.amount.toStringAsFixed(2).replaceAll('.', ',')}';
    return switch (t.type) {
      'income' => '+ $formatted',
      'transfer' => formatted,
      _ => '- $formatted',
    };
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => {
        HapticFeedback.lightImpact(),
        pushTransactionDetail(
          context,
          TransactionDetail(
            id: t.id,
            title: t.title,
            amount: t.amount,
            type: switch (t.type) {
              'income' => TransactionDetailType.receita,
              'transfer' => TransactionDetailType.transferencia,
              _ => TransactionDetailType.despesa,
            },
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
            Container(
              width: AppSizes.listItemIconSize,
              height: AppSizes.listItemIconSize,
              decoration: BoxDecoration(
                color: _iconBg(colors),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                CategoryIcons.fromName(t.title),
                size: 20,
                color: _amountColor(colors),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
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
            Text(
              _amountText,
              style: AppTypography.amountSmStyle.copyWith(
                color: _amountColor(colors),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
