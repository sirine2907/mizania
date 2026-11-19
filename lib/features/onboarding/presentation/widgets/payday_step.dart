import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/utils/thousands_input_formatter.dart';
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

/// Days 1 to 31 in a row that scrolls sideways. Six fit on screen, like
/// 24 to 29 in Figma, and it opens scrolled to the selected day.
class PaydayPicker extends StatefulWidget {
  final int selected;
  final ValueChanged<int> onSelected;

  const PaydayPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<PaydayPicker> createState() => _PaydayPickerState();
}

class _PaydayPickerState extends State<PaydayPicker> {
  static const double _tile = 50;
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showSelected());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Puts the selected day 4th from the left, like 27 in the Figma row.
  void _showSelected() {
    if (!_scroll.hasClients) return;
    final width = _scroll.position.viewportDimension;
    final gap = (width - 6 * _tile) / 5;
    final offset = (widget.selected - 4) * (_tile + gap);
    _scroll.jumpTo(offset.clamp(0.0, _scroll.position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Spacing so exactly 6 tiles fill the width (8.4px on a 342px row)
        final gap = (constraints.maxWidth - 6 * _tile) / 5;

        return SizedBox(
          height: 58,
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemCount: 31,
            separatorBuilder: (_, _) => SizedBox(width: gap),
            itemBuilder: (context, index) {
              final day = index + 1;
              return ChoiceTile(
                label: '$day',
                semanticLabel: 'Paid on the $day',
                selected: day == widget.selected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onSelected(day);
                },
              );
            },
          ),
        );
      },
    );
  }
}
