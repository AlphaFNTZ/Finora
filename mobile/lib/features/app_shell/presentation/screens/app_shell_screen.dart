import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_motion.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../core/services/keyboard_service.dart';
import '../../domain/enums/app_shell_tabs.dart';

// --- AppShell ---
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.screens,
    this.initialTab = AppTab.home,
  }) : assert(screens.length == 4, 'AppShell requer exatamente 4 telas.');

  final List<Widget> screens;
  final AppTab initialTab;

  static AppShellState of(BuildContext context) {
    final state = context.findAncestorStateOfType<AppShellState>();
    assert(state != null, 'AppShell.of() chamado fora de um AppShell.');
    return state!;
  }

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  late AppTab _currentTab;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    _pageController = PageController(initialPage: _currentTab.index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void goTo(AppTab tab) => _onTabSelected(tab);

  void _onTabSelected(AppTab tab) {
    if (_currentTab == tab) return;
    HapticFeedback.lightImpact();
    _pageController.animateToPage(
      tab.index,
      duration: AppMotion.normal,
      curve: AppMotion.enter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final keyboardVisible = context.watch<KeyboardService>().isVisible;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // --- telas com fade nas bordas ---
          _EdgeFadeWrapper(
            child: PageView(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) {
                setState(() {
                  _currentTab = AppTab.values[index];
                });
              },
              children: widget.screens,
            ),
          ),

          // --- barra de navegação ---
          AnimatedPositioned(
            duration: AppMotion.normal,
            curve: AppMotion.enter,
            left: 0,
            right: 0,
            bottom: keyboardVisible
                ? -AppSizes.bottomNavHeight - 100
                : bottomPadding + AppSpacing.md,
            child: AnimatedOpacity(
              duration: AppMotion.normal,
              opacity: keyboardVisible ? 0 : 1,
              child: Center(
                child: _FloatingNavBar(
                  currentTab: _currentTab,
                  onTabSelected: _onTabSelected,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- EdgeFadeWrapper ---
class _EdgeFadeWrapper extends StatelessWidget {
  const _EdgeFadeWrapper({required this.child});

  final Widget child;

  // altura da área de fade
  static const double _fadeHeight = 64;

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = context.watch<KeyboardService>().isVisible;

    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.white,
          Colors.white,
          keyboardVisible ? Colors.white : Colors.transparent,
        ],
        stops: [
          0,
          _fadeHeight / bounds.height,
          1 - (_fadeHeight / bounds.height),
          1,
        ],
      ).createShader(bounds),
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}

// --- FloatingNavBar ---
class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.currentTab,
    required this.onTabSelected,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;

  static const _items = [
    _TabItem(AppTab.home, Icons.home_filled),
    _TabItem(AppTab.quickEntry, Icons.add_box_outlined),
    _TabItem(AppTab.transactions, Icons.inbox_rounded),
    _TabItem(AppTab.reports, Icons.wysiwyg_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return _NavBarContainer(
      colors: colors,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          for (final item in _items)
            _NavItem(
              item: item,
              isSelected: currentTab == item.tab,
              colors: colors,
              onTap: () => onTabSelected(item.tab),
            ),
        ],
      ),
    );
  }
}

// --- NavBarContainer ---
class _NavBarContainer extends StatelessWidget {
  const _NavBarContainer({required this.colors, required this.child});

  final AppColorScheme colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.bottomNavHeight,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.backgroundBase,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.borderDefault),
      ),
      child: child,
    );
  }
}

// --- TabItem ---
class _TabItem {
  const _TabItem(this.tab, this.icon);

  final AppTab tab;
  final IconData icon;
}

// --- NavItem ---
class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.item,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final _TabItem item;
  final bool isSelected;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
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
    await _controller.forward();
    await _controller.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = widget.isSelected
        ? widget.colors.textInverse
        : widget.colors.textPrimary;

    final backgroundColor = widget.isSelected
        ? widget.colors.brandPrimary
        : widget.colors.backgroundBase;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: AppSizes.minTouchTarget,
        height: AppSizes.bottomNavHeight,
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: AnimatedContainer(
              duration: AppMotion.normal,
              curve: AppMotion.enter,
              width: AppSizes.buttonHeightSm,
              height: AppSizes.buttonHeightSm,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  child: Icon(
                    widget.item.icon,
                    key: ValueKey(widget.isSelected),
                    size: AppSizes.iconMd,
                    color: iconColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
