import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_motion.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsController>().load();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onBiometriaChanged(bool value) async {
    HapticFeedback.lightImpact();

    await context.read<SettingsController>().toggleBiometric(value);
  }

  void _onActionTap(String action) {
    HapticFeedback.lightImpact();
    // TODO: implementar ações (backup, export JSON, export CSV)
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final settingsController = context.watch<SettingsController>();

    return Scaffold(
      backgroundColor: colors.backgroundBase,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- header ---
              Padding(
                padding: EdgeInsets.only(
                  top: topPad + AppSpacing.lg,
                  left: AppSpacing.screenPadding,
                  right: AppSpacing.screenPadding,
                  bottom: AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    _BackButton(
                      colors: colors,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Configuração',
                        style: AppTypography.h1Style.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- body ---
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(bottom: bottomPad + AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.sm),

                      // --- seção de dados ---
                      _SectionLabel(label: 'DADOS', colors: colors),
                      const SizedBox(height: AppSpacing.sm),

                      Padding(
                        padding: AppSpacing.screenHorizontal,
                        child: _SettingsCard(
                          colors: colors,
                          children: [
                            _SettingsActionRow(
                              label: 'Backup local',
                              colors: colors,
                              onTap: () => _onActionTap('backup'),
                            ),
                            _CardDivider(colors: colors),
                            _SettingsActionRow(
                              label: 'Exportar JSON',
                              colors: colors,
                              onTap: () => _onActionTap('json'),
                            ),
                            _CardDivider(colors: colors),
                            _SettingsActionRow(
                              label: 'Exportar CSV',
                              colors: colors,
                              onTap: () => _onActionTap('csv'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // --- seção de segurança ---
                      _SectionLabel(label: 'SEGURANÇA', colors: colors),
                      const SizedBox(height: AppSpacing.sm),

                      Padding(
                        padding: AppSpacing.screenHorizontal,
                        child: _SettingsCard(
                          colors: colors,
                          children: [
                            _SettingsToggleRow(
                              label: 'Biometria',
                              value: settingsController.biometricEnabled,
                              colors: colors,
                              onChanged: _onBiometriaChanged,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxxl),

                      // --- versão ---
                      Center(
                        child: Text(
                          'Versão 1.0',
                          style: AppTypography.captionStyle.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                      ),
                    ],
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

// --- BackButton ---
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

// --- SectionLabel ---
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.colors});

  final String label;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screenHorizontal,
      child: Text(
        label,
        style: AppTypography.labelStyle.copyWith(
          color: colors.textTertiary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// --- SettingsCard ---
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.colors, required this.children});

  final AppColorScheme colors;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(children: children),
    );
  }
}

// --- CardDivider ---
class _CardDivider extends StatelessWidget {
  const _CardDivider({required this.colors});

  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: colors.borderDefault,
      indent: AppSpacing.screenPadding,
      endIndent: AppSpacing.screenPadding,
    );
  }
}

// --- SettingsActionRow ---
class _SettingsActionRow extends StatefulWidget {
  const _SettingsActionRow({
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  State<_SettingsActionRow> createState() => _SettingsActionRowState();
}

class _SettingsActionRowState extends State<_SettingsActionRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.fast);
    _scale = Tween<double>(
      begin: 1,
      end: 0.98,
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
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: AppTypography.bodyMediumStyle.copyWith(
                    color: widget.colors.textPrimary,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: AppSizes.iconSm + 2,
                color: widget.colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- SettingsToggleRow ---
class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.label,
    required this.value,
    required this.colors,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final AppColorScheme colors;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMediumStyle.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: colors.brandPrimary,
            activeTrackColor: colors.brandPrimaryMuted,
            inactiveThumbColor: colors.textTertiary,
            inactiveTrackColor: colors.backgroundMuted,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

//TODO: Retirar esse helper de dentro da tela
void pushSettings(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: AppMotion.normal,
      reverseTransitionDuration: AppMotion.normal,
      // ignore: unnecessary_underscores
      pageBuilder: (_, _, ___) => const SettingsScreen(),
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
