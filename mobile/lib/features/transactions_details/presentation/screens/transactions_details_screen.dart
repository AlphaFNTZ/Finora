import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_motion.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../transactions/domain/mapper/category_icons_mapper.dart';
import '../../../transactions/presentation/controllers/transaction_controller.dart';

//TODO: Retirar esse enum de dentro da tela
enum TransactionDetailType { receita, despesa, transferencia }

class TransactionDetail {
  const TransactionDetail({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.categoryIcon,
    required this.date,
    this.notes,
    this.paymentMethod,
  });

  final String id;
  final String title;
  final double amount;
  final TransactionDetailType type;
  final String category;
  final IconData categoryIcon;
  final DateTime date;
  final String? notes;
  final String? paymentMethod;
}

class TransactionDetailScreen extends StatefulWidget {
  const TransactionDetailScreen({super.key, required this.transaction});

  final TransactionDetail transaction;

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: AppMotion.slow,
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: AppMotion.enter,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: AppMotion.enter));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  TransactionDetail get _t => widget.transaction;

  Color _semanticColor(AppColorScheme colors) => switch (_t.type) {
    TransactionDetailType.receita => colors.income,
    TransactionDetailType.despesa => colors.expense,
    TransactionDetailType.transferencia => colors.transfer,
  };

  Color _semanticMutedColor(AppColorScheme colors) => switch (_t.type) {
    TransactionDetailType.receita => colors.incomeMuted,
    TransactionDetailType.despesa => colors.expenseMuted,
    TransactionDetailType.transferencia => colors.transferMuted,
  };

  String get _typeLabel => switch (_t.type) {
    TransactionDetailType.receita => 'Receita',
    TransactionDetailType.despesa => 'Despesa',
    TransactionDetailType.transferencia => 'Transferência',
  };

  String get _amountPrefix => switch (_t.type) {
    TransactionDetailType.receita => '+',
    TransactionDetailType.despesa => '−',
    TransactionDetailType.transferencia => '',
  };

  String _formatDate(DateTime date) {
    const months = [
      '',
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month]} ${date.year} · $h:$m';
  }

  String _formatCurrency(double value) {
    final parts = value.toStringAsFixed(2).split('.');
    final reais = _addThousandSeparator(parts[0]);
    return 'R\$ $reais,${parts[1]}';
  }

  String _addThousandSeparator(String s) {
    final result = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) result.write('.');
      result.write(s[i]);
    }
    return result.toString();
  }

  Future<void> _onDeleteTap(AppColorScheme colors) async {
    HapticFeedback.lightImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DeleteDialog(colors: colors),
    );

    if (confirmed == true && mounted) {
      await context.read<TransactionController>().delete(_t.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final semanticColor = _semanticColor(colors);
    final semanticMuted = _semanticMutedColor(colors);

    return Scaffold(
      backgroundColor: colors.backgroundBase,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: Column(
            children: [
              // --- header ---
              _DetailHeader(
                topPad: topPad,
                colors: colors,
                onBack: () => Navigator.of(context).pop(),
              ),

              // --- body ---
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: Column(
                      children: [
                        // --- valor ---
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPadding,
                            vertical: AppSpacing.xxl,
                          ),
                          child: _AmountHero(
                            amountPrefix: _amountPrefix,
                            amount: _formatCurrency(_t.amount),
                            typeLabel: _typeLabel,
                            category: _t.category,
                            icon: CategoryIcons.fromName(_t.title),
                            semanticColor: semanticColor,
                            semanticMuted: semanticMuted,
                            colors: colors,
                          ),
                        ),

                        // --- detalhes ---
                        _DetailCard(
                          transaction: _t,
                          colors: colors,
                          formatDate: _formatDate,
                        ),

                        // --- botao de excluir ---
                        _DeleteButton(
                          bottomPad: bottomPad,
                          colors: colors,
                          onTap: () => _onDeleteTap(colors),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- DetailHeader ---
class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.topPad,
    required this.colors,
    required this.onBack,
  });

  final double topPad;
  final AppColorScheme colors;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: topPad + AppSpacing.lg,
        left: AppSpacing.screenPadding,
        right: AppSpacing.screenPadding,
        bottom: AppSpacing.md,
      ),
      child: Row(
        children: [
          _BackButton(colors: colors, onTap: onBack),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Movimentação',
              style: AppTypography.h1Style.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatefulWidget {
  const _BackButton({required this.colors, required this.onTap});

  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  State<_BackButton> createState() => _BackButtonState();
}

class _BackButtonState extends State<_BackButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.fast);
    _scale = Tween<double>(
      begin: 1,
      end: 0.82,
    ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.standard));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    HapticFeedback.lightImpact();
    await _controller.forward();
    await _controller.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: widget.colors.backgroundSurface,
            borderRadius: AppRadius.buttonBorderRadius,
            border: Border.all(color: widget.colors.borderDefault),
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: AppSizes.iconSm + 2,
            color: widget.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// --- AmountHero ---
class _AmountHero extends StatelessWidget {
  const _AmountHero({
    required this.amountPrefix,
    required this.amount,
    required this.typeLabel,
    required this.category,
    required this.icon,
    required this.semanticColor,
    required this.semanticMuted,
    required this.colors,
  });

  final String amountPrefix;
  final String amount;
  final String typeLabel;
  final String category;
  final IconData icon;
  final Color semanticColor;
  final Color semanticMuted;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: semanticMuted,
            borderRadius: AppRadius.cardBorderRadius,
          ),
          child: Icon(icon, size: AppSizes.iconLg, color: semanticColor),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '$amountPrefix $amount',
          style: AppTypography.displayStyle.copyWith(
            color: semanticColor,
            fontSize: 36,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '$typeLabel · $category',
          style: AppTypography.captionStyle.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// --- DetailCard ---
class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.transaction,
    required this.colors,
    required this.formatDate,
  });

  final TransactionDetail transaction;
  final AppColorScheme colors;
  final String Function(DateTime) formatDate;

  @override
  Widget build(BuildContext context) {
    final rows = <_DetailRow>[
      _DetailRow(label: 'Descrição', value: transaction.title),
      _DetailRow(label: 'Categoria', value: transaction.category),
      _DetailRow(label: 'Data', value: formatDate(transaction.date)),
      if (transaction.paymentMethod != null)
        _DetailRow(label: 'Pagamento', value: transaction.paymentMethod!),
      _DetailRow(
        label: 'Notas',
        value: transaction.notes?.isNotEmpty == true ? transaction.notes! : '−',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            _DetailRowWidget(row: rows[i], colors: colors),
            if (i < rows.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: colors.borderDefault,
                indent: AppSpacing.screenPadding,
                endIndent: AppSpacing.screenPadding,
              ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;
}

class _DetailRowWidget extends StatelessWidget {
  const _DetailRowWidget({required this.row, required this.colors});

  final _DetailRow row;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              row.label,
              style: AppTypography.captionStyle.copyWith(
                color: colors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              row.value,
              style: AppTypography.bodyMediumStyle.copyWith(
                color: colors.textPrimary,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

// --- DeleteButton ---
class _DeleteButton extends StatefulWidget {
  const _DeleteButton({
    required this.bottomPad,
    required this.colors,
    required this.onTap,
  });

  final double bottomPad;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  State<_DeleteButton> createState() => _DeleteButtonState();
}

class _DeleteButtonState extends State<_DeleteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.fast);
    _scale = Tween<double>(
      begin: 1,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.standard));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _controller.forward();
    await _controller.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        0,
        AppSpacing.md,
        0,
        widget.bottomPad + AppSpacing.xl,
      ),
      child: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            height: AppSizes.buttonHeightLg,
            decoration: BoxDecoration(
              color: widget.colors.expenseMuted,
              borderRadius: AppRadius.buttonBorderRadius,
            ),
            child: Center(
              child: Text(
                'Excluir movimentação',
                style: AppTypography.bodyMediumStyle.copyWith(
                  color: widget.colors.expense,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- DeleteDialog ---
class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.colors});

  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: colors.backgroundElevated,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardBorderRadius),
      title: Text(
        'Excluir movimentação?',
        style: AppTypography.h2Style.copyWith(color: colors.textPrimary),
      ),
      content: Text(
        'Essa ação não pode ser desfeita. A movimentação será removida permanentemente.',
        style: AppTypography.bodyStyle.copyWith(color: colors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'Cancelar',
            style: AppTypography.bodyMediumStyle.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Excluir',
            style: AppTypography.bodyMediumStyle.copyWith(
              color: colors.expense,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// --- Helpers ---

void pushTransactionDetail(BuildContext context, TransactionDetail detail) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: AppMotion.normal,
      reverseTransitionDuration: AppMotion.normal,
      pageBuilder: (context, animation, secondaryAnimation) =>
          TransactionDetailScreen(transaction: detail),
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: AppMotion.enter),
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: animation, curve: AppMotion.enter),
                ),
            child: child,
          ),
        );
      },
    ),
  );
}
