import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/mizania_button.dart';

/// Layout of the "01 · Onboarding — Payday" frame, shared by every step:
/// progress dots and Skip, the gradient card with an emoji, the title,
/// the text, the step's own fields and the Continue button.
class OnboardingLayout extends StatelessWidget {
  /// 0-based.
  final int step;
  final int stepCount;
  final String emoji;
  final String title;
  final String body;
  final List<Widget> children;
  final String buttonLabel;
  final VoidCallback? onContinue;
  final VoidCallback onSkip;
  final bool isLoading;

  const OnboardingLayout({
    super.key,
    required this.step,
    required this.stepCount,
    required this.emoji,
    required this.title,
    required this.body,
    required this.children,
    required this.onContinue,
    required this.onSkip,
    this.buttonLabel = 'Continue',
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Figma's 200px card, a bit shorter on phones under 860px so the
    // whole step fits without scrolling
    final heroHeight = MediaQuery.sizeOf(context).height < 860 ? 176.0 : 200.0;

    final content = <Widget>[
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ProgressDots(current: step, count: stepCount),
          Semantics(
            button: true,
            child: InkResponse(
              onTap: isLoading ? null : onSkip,
              radius: 28,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Skip',
                  style: AppTextStyles.labelSemiBold.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      _HeroCard(
        emoji: emoji,
        label: 'Step ${step + 1} of $stepCount',
        height: heroHeight,
      ),
      Text(title, style: AppTextStyles.h1.copyWith(color: AppColors.ink)),
      Text(
        body,
        style: AppTextStyles.bodyRegular.copyWith(color: AppColors.muted),
      ),
      ...children,
    ];

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < content.length; i++) ...[
                  if (i > 0) const SizedBox(height: 24),
                  content[i],
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, bottom > 16 ? bottom : 16),
          child: MizaniaButton(
            label: buttonLabel,
            onPressed: onContinue,
            isLoading: isLoading,
          ),
        ),
      ],
    );
  }
}

/// Three dots: done steps are violet dots, the current one a long violet
/// pill, the next ones lavender.
class ProgressDots extends StatelessWidget {
  final int current;
  final int count;

  const ProgressDots({super.key, required this.current, required this.count});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${current + 1} of $count',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: i == current ? 28 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: i <= current ? AppColors.violet : AppColors.surface2,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String emoji;
  final String label;
  final double height;

  const _HeroCard({
    required this.emoji,
    required this.label,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // Same as the 142deg CSS gradient in Figma on a 342x200 card
        gradient: const LinearGradient(
          begin: Alignment(-0.66, -1.45),
          end: Alignment(0.66, 1.45),
          colors: [AppColors.violet, AppColors.coral],
          stops: [0, 0.714],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Text(
              emoji,
              style: AppTextStyles.amountXl.copyWith(fontSize: 64),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTextStyles.labelSemiBold.copyWith(
              color: AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

/// White card with a violet border while focused, like the income field
/// in Figma.
class FieldCard extends StatelessWidget {
  final bool focused;
  final Widget child;
  final String caption;

  const FieldCard({
    super.key,
    required this.focused,
    required this.child,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: focused ? AppColors.violet : AppColors.surface2,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
          const SizedBox(height: 4),
          Text(
            caption,
            style: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// Small bold label above a field ("When do you get paid?").
class FieldLabel extends StatelessWidget {
  final String text;

  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.labelSemiBold.copyWith(color: AppColors.ink),
    );
  }
}

/// 50 x 58 tile used for paydays and reminder times.
class ChoiceTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double? width;
  final String? semanticLabel;

  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.width = 50,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.violet : AppColors.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            width: width,
            height: 58,
            child: Center(
              child: Text(
                label,
                style: AppTextStyles.h2.copyWith(
                  color: selected ? AppColors.surface : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
