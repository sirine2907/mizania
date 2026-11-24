import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/mizania_button.dart';
import '../../../../core/widgets/mizania_sheet.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/segmented_toggle.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/debt.dart';
import '../cubit/kredi_cubit.dart';
import '../widgets/debt_sheet.dart';

/// Kredi, built from the "07 · Kredi (debts)" frame.
class KrediPage extends StatelessWidget {
  const KrediPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const KrediPage());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<KrediCubit>()..start(),
      child: const KrediView(),
    );
  }
}

class KrediView extends StatelessWidget {
  const KrediView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KrediCubit>();
    final state = context.watch<KrediCubit>().state;
    final summary = state.summary;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const PageHeader(
              title: 'Kredi',
              subtitle: 'Who owes who, no awkward reminders',
              showBack: true,
            ),
            const SizedBox(height: 16),
            SegmentedToggle<DebtDirection>(
              options: const {
                DebtDirection.theyOwe: 'They owe me',
                DebtDirection.iOwe: 'I owe',
              },
              value: state.direction,
              onChanged: cubit.directionChanged,
            ),
            const SizedBox(height: 16),
            if (summary == null)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.violet),
                ),
              )
            else ...[
              _SummaryCard(summary: summary, now: cubit.clock()),
              const SizedBox(height: 16),
              if (summary.debts.isNotEmpty) ...[
                _DebtList(debts: summary.debts),
                const SizedBox(height: 16),
              ],
              MizaniaButton(
                label: '+ New kredi',
                onPressed: () => _add(context, state.direction),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context, DebtDirection direction) async {
    final cubit = context.read<KrediCubit>();
    final today = cubit.clock();
    final result = await showMizaniaSheet<DebtSheetResult>(
      context,
      builder: (_) => DebtSheet(
        debt: Debt(person: '', amount: 0, direction: direction, date: today),
        today: today,
      ),
    );
    if (result != null) await cubit.save(result.debt);
  }
}

/// Mint card when people owe me, coral when I owe: the total, how many
/// people and how old the oldest one is.
class _SummaryCard extends StatelessWidget {
  final KrediSummary summary;
  final DateTime now;

  const _SummaryCard({required this.summary, required this.now});

  @override
  Widget build(BuildContext context) {
    const white = AppColors.surface;
    final theyOwe = summary.direction == DebtDirection.theyOwe;
    final total = summary.total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theyOwe
              ? const [AppColors.mint, AppColors.sky]
              : const [AppColors.coral, AppColors.violet],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            theyOwe ? 'They owe you' : 'You owe',
            style: AppTextStyles.labelSemiBold.copyWith(color: white),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  MoneyFormat.dinars(total),
                  style: AppTextStyles.amountXl.copyWith(color: white),
                ),
                const SizedBox(width: 2),
                Text(
                  MoneyFormat.millimesPart(total),
                  style: AppTextStyles.h2.copyWith(color: white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _caption(),
            style: AppTextStyles.captionMedium.copyWith(color: white),
          ),
        ],
      ),
    );
  }

  String _caption() {
    final people = summary.peopleCount;
    if (people == 0) return 'All square 🤝';

    final who = people == 1 ? '1 person' : '$people people';
    final days = summary.oldestDays(now) ?? 0;
    final age = switch (days) {
      0 => 'oldest today',
      1 => 'oldest yesterday',
      _ => 'oldest $days days ago',
    };
    return '$who · $age';
  }
}

class _DebtList extends StatelessWidget {
  final List<Debt> debts;

  const _DebtList({required this.debts});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          for (var i = 0; i < debts.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.surface2),
            _DebtRow(debt: debts[i], index: i),
          ],
        ],
      ),
    );
  }
}

/// Avatar with the initial, name, "Concert tickets · 18 Oct", the amount
/// and the "Mark paid" button.
class _DebtRow extends StatelessWidget {
  final Debt debt;

  /// Picks the avatar color, so neighbours never match.
  final int index;

  const _DebtRow({required this.debt, required this.index});

  static const _avatarColors = [
    AppColors.tintYellow,
    AppColors.tintSky,
    AppColors.tintMint,
    AppColors.tintCoral,
    AppColors.tintViolet,
  ];

  @override
  Widget build(BuildContext context) {
    final theyOwe = debt.direction == DebtDirection.theyOwe;
    final date = DateFormat('d MMM').format(debt.date);
    final subtitle = debt.note.isEmpty ? date : '${debt.note} · $date';
    final sign = theyOwe ? '+' : '-';

    return InkWell(
      onTap: () => _edit(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _avatarColors[index % _avatarColors.length],
                shape: BoxShape.circle,
              ),
              child: Text(
                debt.person.trim()[0].toUpperCase(),
                style: AppTextStyles.h2.copyWith(color: AppColors.ink),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    debt.person,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.captionMedium.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign${MoneyFormat.full(debt.amount)}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theyOwe ? AppColors.mint : AppColors.coral,
                  ),
                ),
                const SizedBox(height: 6),
                Material(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => _markPaid(context),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        'Mark paid',
                        style: AppTextStyles.captionMedium.copyWith(
                          color: AppColors.violet,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markPaid(BuildContext context) async {
    final cubit = context.read<KrediCubit>();
    final messenger = ScaffoldMessenger.of(context);
    await cubit.markPaid(debt);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${debt.person} is all square 🤝'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.undoPaid(debt),
          ),
        ),
      );
  }

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<KrediCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showMizaniaSheet<DebtSheetResult>(
      context,
      builder: (_) => DebtSheet(debt: debt, today: cubit.clock()),
    );
    if (result == null) return;

    if (!result.deleted) {
      await cubit.save(result.debt);
      return;
    }
    await cubit.delete(debt);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted the kredi with ${debt.person}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.restore(debt),
          ),
        ),
      );
  }
}
