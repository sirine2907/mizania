import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/mizania_button.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../injection_container.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../../transactions/presentation/utils/category_tone_colors.dart';
import '../../domain/entities/savings_pot.dart';
import '../cubit/pots_cubit.dart';
import '../pot_actions.dart';
import '../pot_presets.dart';
import '../widgets/pot_cards.dart';

/// Seasonal budgets, built from the "05 · Seasonal budgets" frame.
class SeasonalPage extends StatelessWidget {
  const SeasonalPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const SeasonalPage());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PotsCubit>(param1: PotKind.seasonal)..start(),
      child: const SeasonalView(),
    );
  }
}

class SeasonalView extends StatelessWidget {
  const SeasonalView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PotsCubit>();
    final state = context.watch<PotsCubit>().state;
    final now = cubit.clock();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const PageHeader(
              title: 'Seasonal',
              subtitle: 'Plan the months that wreck budgets',
              showBack: true,
            ),
            const SizedBox(height: 14),
            if (state is PotsLoaded) ...[
              if (state.pots.isEmpty) const _Suggestions(),
              for (final pot in state.pots) ...[
                SeasonalCard(
                  pot: pot,
                  now: now,
                  onTap: () => openPot(context, cubit, pot),
                ),
                const SizedBox(height: 14),
              ],
              MizaniaButton(
                label: '+ New seasonal budget',
                variant: ButtonVariant.secondary,
                onPressed: () => editPot(
                  context,
                  cubit,
                  const SavingsPot(
                    kind: PotKind.seasonal,
                    name: '',
                    emoji: '🌙',
                    tone: CategoryTone.violet,
                    target: 0,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shown while there's nothing yet: the usual Tunisian money-heavy months,
/// one tap to start from them.
class _Suggestions extends StatelessWidget {
  const _Suggestions();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PotsCubit>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ramadan, Aïd, the rentrée... they come every year and always '
            'cost more than a normal month. Put a little aside every payday '
            'so they stop eating your budget.',
            style: AppTextStyles.bodyRegular.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final template in seasonalTemplates)
                ActionChip(
                  avatar: Text(template.emoji),
                  label: Text(template.name),
                  labelStyle: AppTextStyles.labelSemiBold.copyWith(
                    color: AppColors.ink,
                  ),
                  backgroundColor: template.tone.tint,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onPressed: () => editPot(context, cubit, template),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
