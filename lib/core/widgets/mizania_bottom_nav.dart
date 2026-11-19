import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Tabs of the bottom nav, in the order they appear.
enum NavTab { home, stats, budgets, me }

/// "Bottom Nav" component from Figma: four tabs with the gradient add
/// button in the middle.
class MizaniaBottomNav extends StatelessWidget {
  final NavTab currentTab;
  final ValueChanged<NavTab> onTabSelected;
  final VoidCallback onAddPressed;

  const MizaniaBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    required this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Figma keeps 20px under the tabs for the home indicator.
    final bottomInset = math.max(20.0, MediaQuery.paddingOf(context).bottom);

    return Container(
      height: 68 + bottomInset,
      padding: EdgeInsets.fromLTRB(28, 0, 28, bottomInset),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.12),
            offset: const Offset(0, -4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _tab(NavTab.home, 'Home', 'assets/icons/home.svg'),
          _tab(NavTab.stats, 'Stats', 'assets/icons/stats.svg'),
          _AddButton(onPressed: onAddPressed),
          _tab(NavTab.budgets, 'Budgets', 'assets/icons/wallet.svg'),
          _tab(NavTab.me, 'Me', 'assets/icons/user.svg'),
        ],
      ),
    );
  }

  Widget _tab(NavTab tab, String label, String iconPath) {
    return _NavItem(
      label: label,
      iconPath: iconPath,
      selected: tab == currentTab,
      onTap: () => onTabSelected(tab),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final String iconPath;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.iconPath,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.violet : AppColors.muted;

    return Semantics(
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.captionMedium.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add expense',
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [AppColors.violet, AppColors.coral],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.violet.withValues(alpha: 0.35),
              offset: const Offset(0, 6),
              blurRadius: 16,
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/plus.svg',
                width: 26,
                height: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
