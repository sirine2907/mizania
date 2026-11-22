import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/segmented_toggle.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/spending_period.dart';
import '../bloc/stats_bloc.dart';
import '../widgets/spending_charts.dart';

/// The Stats tab, built from the "06 · Stats" frame.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StatsBloc>()..add(const StatsStarted()),
      child: const StatsView(),
    );
  }
}

class StatsView extends StatefulWidget {
  const StatsView({super.key});

  @override
  State<StatsView> createState() => _StatsViewState();
}

class _StatsViewState extends State<StatsView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // A new week or month may have started while the app was closed
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final bloc = context.read<StatsBloc>();
        bloc.add(StatsStarted(bloc.range));
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<StatsBloc>();
    final state = context.watch<StatsBloc>().state;
    // The bottom nav floats over the list, so leave room for it
    final bottomSpace = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(24, 8, 24, bottomSpace),
          children: [
            const PageHeader(title: 'Stats'),
            const SizedBox(height: 16),
            SegmentedToggle<StatsRange>(
              options: const {
                StatsRange.week: 'Week',
                StatsRange.month: 'Month',
                StatsRange.year: 'Year',
              },
              value: bloc.range,
              onChanged: (range) => bloc.add(StatsStarted(range)),
            ),
            const SizedBox(height: 16),
            switch (state) {
              StatsLoading() => const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.violet),
                ),
              ),
              StatsError() => Center(
                child: TextButton(
                  onPressed: () => bloc.add(StatsStarted(state.range)),
                  child: const Text("Couldn't load your stats. Retry"),
                ),
              ),
              StatsLoaded() => _StatsContent(state: state),
            },
          ],
        ),
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  final StatsLoaded state;

  const _StatsContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<StatsBloc>();
    final periods = state.overview.periods;
    // The first period is only there to compare the first bar with
    final firstBar = periods.length - StatsOverview.barCount;
    final bars = periods.sublist(firstBar);
    final labels = StatsLabels(state.range, bloc.clock());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      labels.title(state.selectedPeriod),
                      style: AppTextStyles.captionMedium.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  _ChangeBadge(
                    change: StatsOverview.changePercent(
                      state.selectedPeriod,
                      state.previousPeriod,
                    ),
                    comparedTo: state.previousPeriod == null
                        ? ''
                        : labels.comparedTo(state.previousPeriod!),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                MoneyFormat.full(state.selectedPeriod.total),
                style: AppTextStyles.amountL.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: 16),
              SpendingBarChart(
                totals: [for (final period in bars) period.total],
                labels: [for (final period in bars) labels.bar(period)],
                selected: state.selected - firstBar,
                onSelected: (index) =>
                    bloc.add(StatsPeriodSelected(index + firstBar)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Where it went',
                style: AppTextStyles.h2.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: 14),
              CategoryDonut(
                slices: donutSlicesFor(state.selectedPeriod.byCategory),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Spent in October", "Oct", "vs Sep"... for each kind of range.
class StatsLabels {
  final StatsRange range;
  final DateTime now;

  StatsLabels(this.range, this.now);

  /// A pay month is named after the month most of its days are in.
  DateTime _middle(SpendingPeriod period) {
    final start = period.start;
    return DateTime(start.year, start.month, start.day + 14);
  }

  bool _isCurrent(SpendingPeriod period) {
    return !now.isBefore(period.start) && now.isBefore(period.end);
  }

  String title(SpendingPeriod period) {
    switch (range) {
      case StatsRange.week:
        if (_isCurrent(period)) return 'Spent this week';
        return 'Spent the week of ${DateFormat('d MMM').format(period.start)}';
      case StatsRange.month:
        return 'Spent in ${DateFormat('MMMM').format(_middle(period))}';
      case StatsRange.year:
        return 'Spent in ${period.start.year}';
    }
  }

  String bar(SpendingPeriod period) {
    switch (range) {
      case StatsRange.week:
        return DateFormat('d/M').format(period.start);
      case StatsRange.month:
        return DateFormat('MMM').format(_middle(period));
      case StatsRange.year:
        return '${period.start.year}';
    }
  }

  String comparedTo(SpendingPeriod previous) {
    switch (range) {
      case StatsRange.week:
        return 'vs week before';
      case StatsRange.month:
        return 'vs ${DateFormat('MMM').format(_middle(previous))}';
      case StatsRange.year:
        return 'vs ${previous.start.year}';
    }
  }
}

/// "↓ 8% vs Sep": mint when spending went down, coral when it went up.
class _ChangeBadge extends StatelessWidget {
  final int? change;
  final String comparedTo;

  const _ChangeBadge({required this.change, required this.comparedTo});

  @override
  Widget build(BuildContext context) {
    final value = change;
    if (value == null) return const SizedBox.shrink();

    final down = value <= 0;
    final arrow = down ? '↓' : '↑';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: down ? AppColors.tintMint : AppColors.tintCoral,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$arrow ${value.abs()}% $comparedTo',
        style: AppTextStyles.captionMedium.copyWith(
          color: down ? AppColors.ink : AppColors.coral,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}
