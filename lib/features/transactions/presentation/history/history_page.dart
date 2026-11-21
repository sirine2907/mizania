import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/transaction.dart';
import '../quick_add/open_quick_add.dart';
import '../widgets/transaction_list.dart';
import 'history_cubit.dart';

/// Every transaction of a pay month, grouped by day.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const HistoryPage());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HistoryCubit>()..start(),
      child: const HistoryView(),
    );
  }
}

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HistoryCubit>().state;

    return Scaffold(
      body: SafeArea(
        child: switch (state) {
          HistoryLoading() => const Center(
            child: CircularProgressIndicator(color: AppColors.violet),
          ),
          HistoryLoaded() => _HistoryContent(state: state),
        },
      ),
    );
  }
}

class _HistoryContent extends StatelessWidget {
  final HistoryLoaded state;

  const _HistoryContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HistoryCubit>();
    final days = _groupByDay(state.transactions);
    final now = cubit.clock();

    var spent = 0;
    for (final transaction in state.transactions) {
      if (transaction.isExpense) spent += -transaction.amount;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        PageHeader(
          title: state.isCurrentMonth ? 'This month' : 'Past month',
          subtitle: DateLabels.payMonth(
            state.period.start,
            state.period.nextPayday,
          ),
          showBack: true,
          action: Row(
            children: [
              _ArrowButton(
                label: '‹',
                semanticLabel: 'Previous month',
                onTap: cubit.previousMonth,
              ),
              _ArrowButton(
                label: '›',
                semanticLabel: 'Next month',
                onTap: state.isCurrentMonth ? null : cubit.nextMonth,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Spent ${MoneyFormat.full(spent)}',
          style: AppTextStyles.labelSemiBold.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        if (days.isEmpty)
          TransactionList(
            transactions: const [],
            onDelete: (_) {},
            onTap: (_) {},
            emptyText: 'Nothing logged in this pay month.',
          ),
        for (final day in days) ...[
          DayTotalHeader(
            title: DateLabels.day(day.first.date, now),
            total: day.fold(0, (sum, t) => sum + t.amount),
          ),
          const SizedBox(height: 12),
          TransactionList(
            transactions: day,
            onDelete: (transaction) => _delete(context, transaction),
            onTap: (transaction) => openEditTransaction(context, transaction),
          ),
          const SizedBox(height: 22),
        ],
      ],
    );
  }

  /// [list] is newest first, so each day comes out newest first too.
  List<List<Transaction>> _groupByDay(List<Transaction> list) {
    final days = <List<Transaction>>[];
    for (final transaction in list) {
      final date = transaction.date;
      final last = days.isEmpty ? null : days.last.first.date;
      final sameDay =
          last != null &&
          last.year == date.year &&
          last.month == date.month &&
          last.day == date.day;
      if (sameDay) {
        days.last.add(transaction);
      } else {
        days.add([transaction]);
      }
    }
    return days;
  }

  void _delete(BuildContext context, Transaction transaction) {
    final cubit = context.read<HistoryCubit>();
    cubit.delete(transaction);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted ${transaction.title}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.restore(transaction),
          ),
        ),
      );
  }
}

class _ArrowButton extends StatelessWidget {
  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;

  const _ArrowButton({
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.h1.copyWith(
                color: onTap == null ? AppColors.surface2 : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
