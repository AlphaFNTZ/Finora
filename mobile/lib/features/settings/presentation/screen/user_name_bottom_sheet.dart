import 'package:finora/features/settings/presentation/provider/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_motion.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';

Future<void> showUserNameBottomSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true, // respeita o teclado
    isDismissible: false, // obriga o preenchimento
    enableDrag: false,
    builder: (_) => const _UserNameSheet(),
  );
}

class _UserNameSheet extends StatefulWidget {
  const _UserNameSheet();

  @override
  State<_UserNameSheet> createState() => _UserNameSheetState();
}

class _UserNameSheetState extends State<_UserNameSheet> {
  final _controller = TextEditingController();
  bool _canSave = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final ok = _controller.text.trim().isNotEmpty;
      if (ok != _canSave) setState(() => _canSave = ok);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!_canSave) return;
    HapticFeedback.lightImpact();
    await context.read<SettingsProvider>().setUserName(_controller.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xl,
        AppSpacing.screenPadding,
        AppSpacing.xl + bottomInset,
      ),
      decoration: BoxDecoration(
        color: colors.backgroundElevated,
        borderRadius: AppRadius.bottomSheetBorderRadius,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- drager ---
          Center(
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: colors.borderStrong,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          Text(
            'Como posso te chamar?',
            style: AppTypography.h2Style.copyWith(color: colors.textPrimary),
          ),

          const SizedBox(height: AppSpacing.xs),

          Text(
            'Seu nome aparecerá na tela inicial.',
            style: AppTypography.captionStyle.copyWith(
              color: colors.textSecondary,
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // --- input ---
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) => _onSave(),
            style: AppTypography.bodyMediumStyle.copyWith(
              color: colors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Seu primeiro nome',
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

          const SizedBox(height: AppSpacing.lg),

          // --- save button ---
          GestureDetector(
            onTap: _canSave ? _onSave : null,
            child: AnimatedContainer(
              duration: AppMotion.normal,
              curve: AppMotion.enter,
              height: AppSizes.buttonHeightLg,
              decoration: BoxDecoration(
                color: _canSave ? colors.brandPrimary : colors.backgroundMuted,
                borderRadius: AppRadius.buttonBorderRadius,
              ),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: AppMotion.fast,
                  style: AppTypography.bodyMediumStyle.copyWith(
                    color: _canSave ? colors.textInverse : colors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                  child: const Text('Continuar'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
