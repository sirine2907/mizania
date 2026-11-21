import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/profile/presentation/cubit/session_cubit.dart';
import 'features/shell/presentation/pages/shell_page.dart';
import 'injection_container.dart';

class MizaniaApp extends StatelessWidget {
  const MizaniaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SessionCubit>()..start(),
      child: MaterialApp(
        title: 'Mizania',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AppGate(),
      ),
    );
  }
}

/// Onboarding on the first launch, the tabs after that. Switches by itself
/// when onboarding saves the profile.
class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionCubit>().state;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: switch (state) {
        SessionLoading() => const ColoredBox(
          key: ValueKey('loading'),
          color: AppColors.background,
          child: SizedBox.expand(),
        ),
        SessionNeedsOnboarding() => const OnboardingPage(
          key: ValueKey('onboarding'),
        ),
        SessionReady() => const ShellPage(key: ValueKey('shell')),
      },
    );
  }
}
