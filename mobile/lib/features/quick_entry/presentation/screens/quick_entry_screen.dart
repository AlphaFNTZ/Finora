import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_motion.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../core/services/keyboard_service.dart';
import '../../../../shared/widgets/header_custom.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transactions_entity.dart';
import '../../../transactions/domain/mapper/category_icons_mapper.dart';
import '../../../transactions/presentation/controllers/transaction_controller.dart';
import '../../domain/enums/quick_entry_enums.dart';

// --- QuickEntryScreen ---
class QuickEntryScreen extends StatefulWidget {
  const QuickEntryScreen({super.key});

  @override
  State<QuickEntryScreen> createState() => _QuickEntryScreenState();
}

class _QuickEntryScreenState extends State<QuickEntryScreen> {
  QuickTransactionType _type = QuickTransactionType.despesa;
  PaymentMethod _paymentMethod = PaymentMethod.debito;
  EntryMethod _entryMethod = EntryMethod.dinheiro;
  Category _category = Category.alimentacao;

  final _inputController = TextEditingController();

  // --- parsed preview a partir do input ---
  ({String title, double? amount})? get _preview {
    final raw = _inputController.text.trim();
    if (raw.isEmpty) return null;

    final regex = RegExp(r'^(\d+(?:[.,]\d{1,2})?)\s+(.+)$');
    final match = regex.firstMatch(raw);
    if (match == null) return null;

    final valueStr = match.group(1)!.replaceAll(',', '.');
    final amount = double.tryParse(valueStr);
    final title = match.group(2)!;

    return (title: title, amount: amount);
  }

  bool get _canSave => _preview?.amount != null;

  Future<void> _onSave() async {
    final preview = _preview;
    if (preview == null || preview.amount == null) return;

    HapticFeedback.lightImpact();

    // Mapeia enums da UI para os ids de categoria do banco
    final categoryId = _type == QuickTransactionType.despesa
        ? _category.categoryId
        : _entryMethod.categoryId;

    final transaction = TransactionEntity(
      id: _generateId(),
      title: preview.title,
      amount: preview.amount!,
      type: _type == QuickTransactionType.receita ? 'income' : 'expense',
      category: CategoryEntity(
        id: categoryId,
        name: _type == QuickTransactionType.despesa
            ? _category.label
            : _entryMethod.label,
        color: '#9AA3B2',
        type: _type == QuickTransactionType.despesa ? 'expense' : 'income',
      ),
      date: DateTime.now(),
      paymentMethod: _type == QuickTransactionType.despesa
          ? _paymentMethod.label
          : _entryMethod.label,
    );

    await context.read<TransactionController>().save(transaction);

    if (mounted) {
      _inputController.clear();
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Center(
            child: Text(
              _type == QuickTransactionType.receita
                  ? 'Receita salva!'
                  : 'Despesa salva!',
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _generateId() => 'txn_${DateTime.now().millisecondsSinceEpoch}';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final keyboardVisible = context.watch<KeyboardService>().isVisible;
    final isSaving = context.watch<TransactionController>().isSaving;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: topPad + AppSpacing.lg,
                bottom: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- header ---
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.screenPadding,
                      right: AppSpacing.screenPadding,
                      bottom: AppSpacing.lg,
                    ),
                    child: HeaderCustom(
                      screen: 'quick_entry',
                      text: 'Entrada rápida',
                      colors: colors,
                      onButtonTap: () {},
                    ),
                  ),

                  // --- seletor de tipo ---
                  Padding(
                    padding: AppSpacing.screenHorizontal,
                    child: _TypeSelector(
                      selected: _type,
                      colors: colors,
                      onChanged: (t) => setState(() => _type = t),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // --- input de valor e nome ---
                  Padding(
                    padding: AppSpacing.screenHorizontal,
                    child: _EntryInput(
                      type: _type,
                      controller: _inputController,
                      colors: colors,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: AppSpacing.screenHorizontal,
                    child: const Divider(height: AppSpacing.sectionGap),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // --- chips de pagamento ---
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: AppSpacing.screenHorizontal,
                      child: _PaymentSelector(
                        selectedPaymentMethod: _paymentMethod,
                        selectedEntryMethod: _entryMethod,
                        type: _type,
                        colors: colors,
                        onChangedPaymentMethod: (p) =>
                            setState(() => _paymentMethod = p),
                        onEntryMethodChanged: (e) =>
                            setState(() => _entryMethod = e),
                      ),
                    ),
                  ),

                  // --- grade de categorias (apenas despesa) ---
                  if (_type == QuickTransactionType.despesa) ...[
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: AppSpacing.screenHorizontal,
                      child: const Divider(height: AppSpacing.sectionGap),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: AppSpacing.screenHorizontal,
                      child: _CategoryGrid(
                        selected: _category,
                        type: _type,
                        colors: colors,
                        onChanged: (c) => setState(() => _category = c),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: AppSpacing.screenHorizontal,
                    child: const Divider(height: AppSpacing.sectionGap),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // --- card de prévia ---
                  AnimatedSize(
                    duration: AppMotion.normal,
                    curve: AppMotion.enter,
                    child: _preview != null
                        ? Padding(
                            padding: const EdgeInsets.only(
                              left: AppSpacing.screenPadding,
                              right: AppSpacing.screenPadding,
                              bottom: AppSpacing.lg,
                            ),
                            child: _PreviewCard(
                              title: _preview!.title,
                              amount: _preview!.amount,
                              type: _type,
                              payment: _paymentMethod,
                              entry: _entryMethod,
                              category: _category,
                              colors: colors,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  // --- botão salvar ---
                  _SaveButton(
                    enabled: _canSave && !isSaving,
                    loading: isSaving,
                    bottomPad: bottomPad,
                    keyboardVisible: keyboardVisible,
                    colors: colors,
                    onPressed: _onSave,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Mapeamento de categorias ---
//TODO: Retirar esse mapeaemento de dentro da tela
extension on Category {
  String get categoryId => switch (this) {
    Category.alimentacao => 'cat_alimentacao',
    Category.transporte => 'cat_transporte',
    Category.moradia => 'cat_moradia',
    Category.lazer => 'cat_lazer',
    Category.saude => 'cat_saude',
    Category.educacao => 'cat_educacao',
  };
}

extension on EntryMethod {
  String get categoryId => switch (this) {
    EntryMethod.dinheiro => 'cat_outros',
    EntryMethod.pix => 'cat_outros',
    EntryMethod.ted => 'cat_outros',
    EntryMethod.folha => 'cat_salario',
  };
}

// --- TypeSelector ---
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({
    required this.selected,
    required this.colors,
    required this.onChanged,
  });

  final QuickTransactionType selected;
  final AppColorScheme colors;
  final ValueChanged<QuickTransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TypeButton(
            label: 'Receita',
            isSelected: selected == QuickTransactionType.receita,
            activeColor: colors.income,
            activeExpenseColor: colors.incomeMuted,
            colors: colors,
            onTap: () => {
              HapticFeedback.lightImpact(),
              onChanged(QuickTransactionType.receita),
            },
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _TypeButton(
            label: 'Despesa',
            isSelected: selected == QuickTransactionType.despesa,
            activeColor: colors.expense,
            activeExpenseColor: colors.expenseMuted,
            colors: colors,
            onTap: () => {
              HapticFeedback.lightImpact(),
              onChanged(QuickTransactionType.despesa),
            },
          ),
        ),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.activeExpenseColor,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
  final Color activeExpenseColor;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.enter,
        height: AppSizes.buttonHeight,
        decoration: BoxDecoration(
          color: isSelected ? activeExpenseColor : colors.backgroundSurface,
          borderRadius: AppRadius.buttonBorderRadius,
          border: Border.all(
            color: isSelected ? activeColor : colors.borderDefault,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.fast,
            style: AppTypography.bodyMediumStyle.copyWith(
              color: isSelected ? activeColor : colors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _EntryInput extends StatelessWidget {
  const _EntryInput({
    required this.type,
    required this.controller,
    required this.colors,
    required this.onChanged,
  });

  final QuickTransactionType type;
  final TextEditingController controller;
  final AppColorScheme colors;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          onChanged: onChanged,
          onTap: () => HapticFeedback.lightImpact(),
          style: AppTypography.bodyMediumStyle.copyWith(
            color: colors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Escreva o valor e o nome...',
            hintStyle: AppTypography.bodyStyle.copyWith(
              color: colors.textTertiary,
            ),
            filled: true,
            fillColor: colors.backgroundSurface,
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
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          type == QuickTransactionType.receita
              ? 'Exemplo: "1500 Salario", "500 Freelancer"'
              : 'Exemplo: "1500 Aluguel", "500 Supermercado"',
          style: AppTypography.captionStyle.copyWith(
            color: colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _PaymentSelector extends StatelessWidget {
  const _PaymentSelector({
    required this.selectedPaymentMethod,
    required this.selectedEntryMethod,
    required this.type,
    required this.colors,
    required this.onChangedPaymentMethod,
    required this.onEntryMethodChanged,
  });

  final PaymentMethod selectedPaymentMethod;
  final EntryMethod selectedEntryMethod;
  final QuickTransactionType type;
  final AppColorScheme colors;
  final ValueChanged<PaymentMethod> onChangedPaymentMethod;
  final ValueChanged<EntryMethod> onEntryMethodChanged;

  Color get _activeColor =>
      type == QuickTransactionType.despesa ? colors.expense : colors.income;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [
        if (type == QuickTransactionType.receita)
          ...EntryMethod.values.map((method) {
            final isSelected = selectedEntryMethod == method;
            return _PaymentChip(
              label: method.label,
              isSelected: isSelected,
              activeColor: _activeColor,
              colors: colors,
              onTap: () => {
                HapticFeedback.lightImpact(),
                onEntryMethodChanged(method),
              },
            );
          }),
        if (type == QuickTransactionType.despesa)
          ...PaymentMethod.values.map((method) {
            final isSelected = selectedPaymentMethod == method;
            return _PaymentChip(
              label: method.label,
              isSelected: isSelected,
              activeColor: _activeColor,
              colors: colors,
              onTap: () => {
                HapticFeedback.lightImpact(),
                onChangedPaymentMethod(method),
              },
            );
          }),
      ],
    );
  }
}

class _PaymentChip extends StatelessWidget {
  const _PaymentChip({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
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
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : colors.backgroundSurface,
          borderRadius: AppRadius.buttonBorderRadius,
          border: Border.all(
            color: isSelected ? activeColor : colors.borderDefault,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.fast,
            style: AppTypography.labelStyle.copyWith(
              color: isSelected ? activeColor : colors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.selected,
    required this.type,
    required this.colors,
    required this.onChanged,
  });

  final Category selected;
  final QuickTransactionType type;
  final AppColorScheme colors;
  final ValueChanged<Category> onChanged;

  Color get _activeColor =>
      type == QuickTransactionType.despesa ? colors.expense : colors.income;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.1,
      children: Category.values.map((cat) {
        return _CategoryTile(
          category: cat,
          isSelected: selected == cat,
          activeColor: _activeColor,
          colors: colors,
          onTap: () => {HapticFeedback.lightImpact(), onChanged(cat)},
        );
      }).toList(),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.isSelected,
    required this.activeColor,
    required this.colors,
    required this.onTap,
  });

  final Category category;
  final bool isSelected;
  final Color activeColor;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.enter,
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : colors.backgroundSurface,
          borderRadius: AppRadius.cardBorderRadius,
          border: Border.all(
            color: isSelected ? activeColor : colors.borderDefault,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CategoryIcons.fromName(category.name),
              size: AppSizes.iconMd,
              color: isSelected ? activeColor : colors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedDefaultTextStyle(
              duration: AppMotion.fast,
              style: AppTypography.captionStyle.copyWith(
                color: isSelected ? activeColor : colors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(category.label, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.title,
    required this.amount,
    required this.type,
    required this.payment,
    required this.entry,
    required this.category,
    required this.colors,
  });

  final String title;
  final double? amount;
  final QuickTransactionType type;
  final PaymentMethod payment;
  final EntryMethod entry;
  final Category category;
  final AppColorScheme colors;

  Color get _activeColor =>
      type == QuickTransactionType.despesa ? colors.expense : colors.income;

  String get _subtitlePayment =>
      'Despesa · ${category.label} · ${payment.label}';

  String get _subtitleEntry => 'Receita · ${entry.label}';

  String get _amountLabel {
    if (amount == null) return '';
    final prefix = type == QuickTransactionType.despesa ? '- ' : '+ ';
    return '$prefix R\$ ${amount!.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.enter,
      padding: AppSpacing.cardAll,
      decoration: BoxDecoration(
        color: _activeColor.withValues(alpha: 0.08),
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: _activeColor, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMediumStyle.copyWith(
                    color: _activeColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  type == QuickTransactionType.despesa
                      ? _subtitlePayment
                      : _subtitleEntry,
                  style: AppTypography.captionStyle.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (amount != null)
            Text(
              _amountLabel,
              style: AppTypography.amountSmStyle.copyWith(color: _activeColor),
            ),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.enabled,
    required this.loading,
    required this.bottomPad,
    required this.keyboardVisible,
    required this.colors,
    required this.onPressed,
  });

  final bool enabled;
  final bool loading;
  final double bottomPad;
  final bool keyboardVisible;
  final AppColorScheme colors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: AppMotion.normal,
      curve: AppMotion.enter,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        keyboardVisible
            ? AppSpacing.md
            : bottomPad + AppSizes.bottomNavHeight + AppSpacing.xxxl,
      ),
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        child: AnimatedContainer(
          duration: AppMotion.normal,
          curve: AppMotion.enter,
          height: AppSizes.buttonHeightLg,
          decoration: BoxDecoration(
            color: enabled ? colors.brandPrimary : colors.backgroundMuted,
            borderRadius: AppRadius.buttonBorderRadius,
          ),
          child: Center(
            child: loading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.textInverse,
                    ),
                  )
                : AnimatedDefaultTextStyle(
                    duration: AppMotion.fast,
                    style: AppTypography.bodyMediumStyle.copyWith(
                      color: enabled ? colors.textInverse : colors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                    child: const Text('Salvar movimentação'),
                  ),
          ),
        ),
      ),
    );
  }
}
