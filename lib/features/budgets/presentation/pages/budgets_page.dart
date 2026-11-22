import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/widgets/mizania_button.dart';
import '../../../../core/widgets/mizania_sheet.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../injection_container.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../domain/entities/budget.dart';
import '../bloc/budgets_bloc.dart';
import '../widgets/budget_cards.dart';
import '../widgets/budget_sheet.dart';

/// The Budgets tab, built from the "04 · Budgets" frame.
class BudgetsPage extends StatelessWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BudgetsBloc>()..add(const BudgetsStarted()),
      child: const BudgetsView(),
    );
  }
}

class BudgetsView extends StatefulWidget {
  const BudgetsView({super.key});

  @override
  State<BudgetsView> createState() => _BudgetsViewState();
}

class _BudgetsViewState extends State<BudgetsView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // A new pay month may have started while the app was in the background
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<BudgetsBloc>().add(const BudgetsStarted()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BudgetsBloc>().state;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (state) {
          BudgetsLoading() => const Center(
            child: CircularProgressIndicator(color: AppColors.violet),
          ),
          BudgetsError() => Center(
            child: TextButton(
              onPressed: () =>
                  context.read<BudgetsBloc>().add(const BudgetsStarted()),
              child: const Text("Couldn't load your budgets. Retry"),
            ),
          ),
          BudgetsLoaded() => _BudgetsContent(overview: state.overview),
        },
      ),
    );
  }
}

class _BudgetsContent extends StatelessWidget {
  final BudgetsOverview overview;

  const _BudgetsContent({required this.overview});

  @override
  Widget build(BuildContext context) {
    // The bottom nav floats over the list, so leave room for it
    final bottomSpace = MediaQuery.paddingOf(context).bottom + 24;
    final canAdd = overview.categoriesWithoutBudget.isNotEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottomSpace),
      children: [
        PageHeader(
          title: 'Budgets',
          subtitle:
              '${DateLabels.payMonth(overview.periodStart, overview.nextPayday)}'
              ' · resets on payday',
        ),
        const SizedBox(height: 14),
        if (overview.budgets.isEmpty)
          const _EmptyBudgets()
        else ...[
          BudgetSummaryCard(overview: overview),
          for (final budget in overview.budgets) ...[
            const SizedBox(height: 14),
            BudgetCard(budget: budget, onTap: () => _edit(context, budget)),
          ],
        ],
        if (canAdd) ...[
          const SizedBox(height: 14),
          MizaniaButton(
            label: '+ Add a budget',
            variant: ButtonVariant.secondary,
            onPressed: () => _add(context, overview.categoriesWithoutBudget),
          ),
        ],
      ],
    );
  }

  Future<void> _add(BuildContext context, List<Category> categories) async {
    final bloc = context.read<BudgetsBloc>();
    final result = await showMizaniaSheet<BudgetSheetResult>(
      context,
      builder: (_) => BudgetSheet(categories: categories),
    );
    final limit = result?.limit;
    if (result != null && limit != null) {
      bloc.add(BudgetSaved(result.categoryId, limit));
    }
  }

  Future<void> _edit(BuildContext context, Budget budget) async {
    final bloc = context.read<BudgetsBloc>();
    final result = await showMizaniaSheet<BudgetSheetResult>(
      context,
      builder: (_) => BudgetSheet(
        categories: [budget.category],
        initialLimit: budget.limit,
      ),
    );
    if (result == null) return;

    final limit = result.limit;
    if (limit == null) {
      bloc.add(BudgetRemoved(result.categoryId));
    } else {
      bloc.add(BudgetSaved(result.categoryId, limit));
    }
  }
}

class _EmptyBudgets extends StatelessWidget {
  const _EmptyBudgets();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🎯', style: AppTextStyles.h1),
          const SizedBox(height: 8),
          Text(
            'No budgets yet',
            style: AppTextStyles.h2.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: 4),
          Text(
            'Give a category a monthly limit, like 150 DT for café, and '
            'watch it fill up until payday.',
            style: AppTextStyles.bodyRegular.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
