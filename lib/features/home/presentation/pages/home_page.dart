import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/mizania_bottom_nav.dart';
import '../../../../injection_container.dart';
import '../../../../core/utils/money_format.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/presentation/quick_add/pages/quick_add_page.dart';
import '../../domain/entities/home_overview.dart';
import '../bloc/home_bloc.dart';
import '../widgets/balance_card.dart';
import '../widgets/home_header.dart';
import '../widgets/quick_categories.dart';
import '../widgets/today_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeBloc>()..add(const HomeStarted()),
      child: const HomeView(),
    );
  }
}

/// The screen itself. Split from [HomePage] so tests can give it their
/// own bloc.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back the next morning should show the new day
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<HomeBloc>().add(const HomeStarted()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: MizaniaBottomNav(
        currentTab: NavTab.home,
        onTabSelected: (tab) {
          if (tab != NavTab.home) _showComingSoon(context, 'This tab');
        },
        onAddPressed: () => openQuickAdd(context),
      ),
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            switch (state) {
              case HomeInitial():
              case HomeLoading():
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.violet),
                );
              case HomeError():
                return _ErrorMessage(
                  message: state.message,
                  onRetry: () {
                    context.read<HomeBloc>().add(const HomeStarted());
                  },
                );
              case HomeLoaded():
                return _HomeContent(overview: state.overview);
            }
          },
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what is coming soon')));
  }
}

/// Opens Quick add (with a category already picked when it comes from a
/// chip) and offers an undo once something is saved.
Future<void> openQuickAdd(BuildContext context, {String? categoryId}) async {
  final bloc = context.read<HomeBloc>();
  final messenger = ScaffoldMessenger.of(context);

  final saved = await Navigator.of(
    context,
  ).push(QuickAddPage.route(categoryId: categoryId));
  if (saved == null) return;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          'Saved ${saved.title} · ${MoneyFormat.full(saved.amount)}',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => bloc.add(HomeTransactionDeleted(saved)),
        ),
      ),
    );
}

class _HomeContent extends StatelessWidget {
  final HomeOverview overview;

  const _HomeContent({required this.overview});

  @override
  Widget build(BuildContext context) {
    // The bottom nav floats over the list, so leave room for it.
    final bottomSpace = MediaQuery.paddingOf(context).bottom + 24;

    return ListView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottomSpace),
      children: [
        HomeHeader(userName: overview.userName, today: overview.today),
        const SizedBox(height: 18),
        BalanceCard(overview: overview),
        const SizedBox(height: 18),
        QuickCategories(
          categories: overview.quickCategories,
          onSelected: (category) =>
              openQuickAdd(context, categoryId: category.id),
        ),
        const SizedBox(height: 18),
        TodaySection(
          total: overview.todayTotal,
          transactions: overview.todayTransactions,
          onDelete: (transaction) => _delete(context, transaction),
        ),
      ],
    );
  }

  void _delete(BuildContext context, Transaction transaction) {
    final bloc = context.read<HomeBloc>();
    bloc.add(HomeTransactionDeleted(transaction));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted ${transaction.title}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => bloc.add(HomeTransactionRestored(transaction)),
          ),
        ),
      );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
