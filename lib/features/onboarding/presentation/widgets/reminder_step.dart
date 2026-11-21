import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/choice_tile.dart';
import '../../../../core/widgets/mizania_switch.dart';
import '../cubit/onboarding_cubit.dart';
import 'onboarding_layout.dart';

/// Step 3 of 3: the daily reminder. The toggle row is the one from the
/// Settings frame.
class ReminderStep extends StatelessWidget {
  const ReminderStep({super.key});

  static const List<int> times = [19 * 60, 20 * 60, 21 * 60, 22 * 60];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    final state = context.watch<OnboardingCubit>().state;

    return OnboardingLayout(
      step: 2,
      stepCount: OnboardingState.stepCount,
      emoji: '🔔',
      title: 'A tiny nudge every evening',
      body:
          'Logging takes 5 seconds. Mizania reminds you once a day, '
          'never more.',
      buttonLabel: 'Start using Mizania',
      isLoading: state.status == OnboardingStatus.saving,
      onSkip: cubit.skip,
      onContinue: state.canContinue ? cubit.next : null,
      children: [
        _ReminderRow(
          value: state.reminderEnabled,
          onChanged: cubit.reminderToggled,
        ),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: state.reminderEnabled ? 1 : 0.4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('Remind me at'),
              const SizedBox(height: 24),
              Row(
                children: [
                  for (var i = 0; i < times.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceTile(
                        width: null,
                        label: _format(times[i]),
                        selected:
                            state.reminderEnabled &&
                            state.reminderMinutes == times[i],
                        onTap: () => cubit.reminderTimeSelected(times[i]),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _format(int minutes) {
    final hours = (minutes ~/ 60).toString().padLeft(2, '0');
    final mins = (minutes % 60).toString().padLeft(2, '0');
    return '$hours:$mins';
  }
}

class _ReminderRow extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ReminderRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.tintYellow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('🔔', style: AppTextStyles.bodyMedium),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Daily reminder',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
            ),
          ),
          MizaniaSwitch(
            value: value,
            onChanged: onChanged,
            semanticLabel: 'Daily reminder',
          ),
        ],
      ),
    );
  }
}
