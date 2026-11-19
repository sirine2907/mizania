import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../cubit/onboarding_cubit.dart';
import 'onboarding_layout.dart';

/// Step 1 of 3: the name shown in "Asslema, ___ 👋" on Home.
class NameStep extends StatefulWidget {
  const NameStep({super.key});

  @override
  State<NameStep> createState() => _NameStepState();
}

class _NameStepState extends State<NameStep> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<OnboardingCubit>().state.name,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    final state = context.watch<OnboardingCubit>().state;

    return OnboardingLayout(
      step: 0,
      stepCount: OnboardingState.stepCount,
      emoji: '👋',
      title: 'Asslema! What should we call you?',
      body:
          'Just your first name. It stays on your phone, like everything '
          'in Mizania.',
      onSkip: cubit.skip,
      onContinue: state.canContinue ? cubit.next : null,
      children: [
        const FieldLabel('Your name'),
        FieldCard(
          // Always violet, like the income field in Figma
          focused: true,
          caption: 'Shown on your home screen',
          child: TextField(
            controller: _controller,
            onChanged: cubit.nameChanged,
            onSubmitted: (_) => cubit.next(),
            maxLength: 24,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            style: AppTextStyles.amountL.copyWith(color: AppColors.ink),
            decoration: InputDecoration.collapsed(
              hintText: 'Yasmine',
              hintStyle: AppTextStyles.amountL.copyWith(
                color: AppColors.surface2,
              ),
            ).copyWith(counterText: ''),
          ),
        ),
      ],
    );
  }
}
