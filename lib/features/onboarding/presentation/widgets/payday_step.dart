import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/utils/thousands_input_formatter.dart';
import '../../../../core/widgets/payday_picker.dart';
import '../cubit/onboarding_cubit.dart';
import 'onboarding_layout.dart';

/// Step 2 of 3, the screen designed in Figma: payday and net salary.
class PaydayStep extends StatefulWidget {
  const PaydayStep({super.key});

  @override
  State<PaydayStep> createState() => _PaydayStepState();
}

class _PaydayStepState extends State<PaydayStep> {
  late final TextEditingController _income;

  @override
  void initState() {
    super.initState();
    final dinars = context.read<OnboardingCubit>().state.incomeDinars;
    _income = TextEditingController(
      text: dinars == 0 ? '' : MoneyFormat.dinars(dinars * 1000),
    );
  }

  @override
  void dispose() {
    _income.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    final state = context.watch<OnboardingCubit>().state;

    return OnboardingLayout(
      step: 1,
      stepCount: OnboardingState.stepCount,
      emoji: '💸',
      title: 'Your month starts on payday',
      body:
          'Mizania counts your month from the day your salary lands, '
          'not the 1st.',
      onSkip: cubit.skip,
      onContinue: state.canContinue ? cubit.next : null,
      children: [
        const FieldLabel('When do you get paid?'),
        PaydayPicker(
          selected: state.paydayDay,
          onSelected: cubit.paydaySelected,
        ),
        const FieldLabel('Monthly income'),
        FieldCard(
          // Always violet, like the income field in Figma
          focused: true,
          caption: 'Net salary, after CNSS',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Grows with the number, but never pushes ",000 DT" out
              Flexible(
                child: IntrinsicWidth(
                  child: TextField(
                    controller: _income,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    onChanged: (text) => cubit.incomeChanged(
                      ThousandsInputFormatter.parse(text),
                    ),
                    style: AppTextStyles.amountL.copyWith(color: AppColors.ink),
                    decoration: InputDecoration.collapsed(
                      hintText: '0',
                      hintStyle: AppTextStyles.amountL.copyWith(
                        color: AppColors.surface2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                ',000 DT',
                style: AppTextStyles.h2.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
