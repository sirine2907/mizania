import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection_container.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/name_step.dart';
import '../widgets/payday_step.dart';
import '../widgets/reminder_step.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OnboardingCubit>(),
      child: const OnboardingView(),
    );
  }
}

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final step = context.select((OnboardingCubit cubit) => cubit.state.step);

    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (before, now) =>
          before.status != now.status ||
          before.notificationsRefused != now.notificationsRefused,
      listener: (context, state) {
        // The app-wide messenger, so the message stays visible on Home
        final messenger = ScaffoldMessenger.of(context);
        if (state.status == OnboardingStatus.failure) {
          messenger.showSnackBar(
            const SnackBar(content: Text("Couldn't save. Try again.")),
          );
        }
        if (state.notificationsRefused) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Notifications are off for Mizania, so no reminder for now.',
              ),
            ),
          );
        }
      },
      // Android back goes to the previous step instead of closing the app
      child: PopScope(
        canPop: step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.read<OnboardingCubit>().back();
        },
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey(step),
                child: switch (step) {
                  0 => const NameStep(),
                  1 => const PaydayStep(),
                  _ => const ReminderStep(),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
