import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/mizania_button.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../../injection_container.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../../transactions/presentation/utils/category_tone_colors.dart';
import '../../domain/entities/savings_pot.dart';
import '../cubit/pots_cubit.dart';
import '../pot_actions.dart';
import '../widgets/pot_cards.dart';

/// Savings goals, built from the "08 · Savings goals" frame.
class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const GoalsPage());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PotsCubit>(param1: PotKind.goal)..start(),
      child: const GoalsView(),
    );
  }
}

class GoalsView extends StatelessWidget {
  const GoalsView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PotsCubit>();
    final state = context.watch<PotsCubit>().state;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const PageHeader(
              title: 'Savings goals',
              subtitle: 'Small wins, every payday',
              showBack: true,
            ),
            const SizedBox(height: 14),
            if (state is PotsLoaded) ...[
              if (state.lastReached != null) ...[
                ReachedBanner(pot: state.lastReached!),
                const SizedBox(height: 14),
              ],
              if (state.pots.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    'A new phone, a week in Djerba, an emergency fund... '
                    'give it a target and fill it up a bit every payday.',
                    style: AppTextStyles.bodyRegular.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ),
              _GoalsGrid(
                goals: state.pots.where((pot) => !pot.isReached).toList(),
              ),
              MizaniaButton(
                label: '+ New goal',
                variant: ButtonVariant.secondary,
                onPressed: () => editPot(
                  context,
                  cubit,
                  const SavingsPot(
                    kind: PotKind.goal,
                    name: '',
                    emoji: '🏖️',
                    tone: CategoryTone.yellow,
                    target: 0,
                  ),
                ),
              ),
              if (state.pots.any((pot) => pot.isReached)) ...[
                const SizedBox(height: 18),
                const SectionLabel('Reached'),
                const SizedBox(height: 12),
                SettingsGroup(
                  children: [
                    for (final pot in state.pots.where((p) => p.isReached))
                      SettingsRow(
                        emoji: pot.emoji,
                        tint: pot.tone.tint,
                        label: pot.name,
                        value: MoneyFormat.full(pot.saved),
                        onTap: () => openPot(context, cubit, pot),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Two goals per row. An odd last one takes the whole width, like Laptop
/// in Figma.
class _GoalsGrid extends StatelessWidget {
  final List<SavingsPot> goals;

  const _GoalsGrid({required this.goals});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PotsCubit>();
    final rows = <Widget>[];

    for (var i = 0; i < goals.length; i += 2) {
      final left = goals[i];
      final right = i + 1 < goals.length ? goals[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: right == null
              ? GoalCard(pot: left, onTap: () => openPot(context, cubit, left))
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: GoalCard(
                          pot: left,
                          onTap: () => openPot(context, cubit, left),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GoalCard(
                          pot: right,
                          onTap: () => openPot(context, cubit, right),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      );
    }

    return Column(children: rows);
  }
}
