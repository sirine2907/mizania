import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/mizania_bottom_nav.dart';
import '../../../budgets/presentation/pages/budgets_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../transactions/presentation/quick_add/open_quick_add.dart';

/// The app after onboarding: the four tabs with the bottom nav. Tabs stay
/// alive in an IndexedStack, so switching back keeps their scroll.
class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  NavTab _tab = NavTab.home;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Android back goes to Home first, then leaves the app
      canPop: _tab == NavTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = NavTab.home);
      },
      child: Scaffold(
        extendBody: true,
        bottomNavigationBar: MizaniaBottomNav(
          currentTab: _tab,
          onTabSelected: (tab) => setState(() => _tab = tab),
          onAddPressed: () => openQuickAdd(context),
        ),
        body: IndexedStack(
          index: _tab.index,
          children: const [
            HomePage(),
            _ComingSoon(title: 'Stats'),
            BudgetsPage(),
            SettingsPage(),
          ],
        ),
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  final String title;

  const _ComingSoon({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$title is coming soon',
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.muted),
      ),
    );
  }
}
