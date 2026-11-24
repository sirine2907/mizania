import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/mizania_sheet.dart';
import '../../../../core/widgets/mizania_switch.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../../injection_container.dart';
import '../../../backup/presentation/backup_page.dart';
import '../../../kredi/presentation/pages/kredi_page.dart';
import '../../../savings/presentation/pages/goals_page.dart';
import '../../../savings/presentation/pages/seasonal_page.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/edit_sheets.dart';
import '../widgets/profile_card.dart';

/// The "Me" tab, built from the "09 · Settings" frame.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsCubit>()..start(),
      child: const SettingsView(),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SettingsCubit>().state;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (state) {
          SettingsLoading() => const Center(
            child: CircularProgressIndicator(color: AppColors.violet),
          ),
          SettingsReady() => _SettingsContent(state: state),
        },
      ),
    );
  }
}

class _SettingsContent extends StatelessWidget {
  final SettingsReady state;

  const _SettingsContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final profile = state.profile;
    // The bottom nav floats over the list, so leave room for it
    final bottomSpace = MediaQuery.paddingOf(context).bottom + 24;

    return ListView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottomSpace),
      children: [
        const PageHeader(title: 'Me'),
        const SizedBox(height: 12),
        ProfileCard(
          name: profile.name,
          savingStreak: state.savingStreak,
          onTap: () async {
            final name = await showMizaniaSheet<String>(
              context,
              builder: (_) => NameSheet(initial: profile.name),
            );
            if (name != null) await cubit.nameChanged(name);
          },
        ),
        const SizedBox(height: 12),
        const SectionLabel('Planning'),
        const SizedBox(height: 12),
        SettingsGroup(
          children: [
            SettingsRow(
              emoji: '🎯',
              tint: AppColors.tintYellow,
              label: 'Savings goals',
              onTap: () => Navigator.of(context).push(GoalsPage.route()),
            ),
            SettingsRow(
              emoji: '🌙',
              tint: AppColors.tintViolet,
              label: 'Seasonal budgets',
              onTap: () => Navigator.of(context).push(SeasonalPage.route()),
            ),
            SettingsRow(
              emoji: '🤝',
              tint: AppColors.tintMint,
              label: 'Kredi',
              onTap: () => Navigator.of(context).push(KrediPage.route()),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SectionLabel('Preferences'),
        const SizedBox(height: 12),
        SettingsGroup(
          children: [
            SettingsRow(
              emoji: '📅',
              tint: AppColors.tintCoral,
              label: 'Payday',
              value: ordinalDay(profile.paydayDay),
              onTap: () async {
                final day = await showMizaniaSheet<int>(
                  context,
                  builder: (_) => PaydaySheet(initial: profile.paydayDay),
                );
                if (day != null) await cubit.paydayChanged(day);
              },
            ),
            SettingsRow(
              emoji: '💵',
              tint: AppColors.tintViolet,
              label: 'Monthly income',
              value: MoneyFormat.full(profile.monthlyIncome),
              onTap: () async {
                final income = await showMizaniaSheet<int>(
                  context,
                  builder: (_) => IncomeSheet(initial: profile.monthlyIncome),
                );
                if (income != null) await cubit.incomeChanged(income);
              },
            ),
            // Dinars only for now, so nothing to pick
            const SettingsRow(
              emoji: '💰',
              tint: AppColors.tintMint,
              label: 'Currency',
              value: 'TND · 3 decimals',
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SectionLabel('Data'),
        const SizedBox(height: 12),
        SettingsGroup(
          children: [
            SettingsRow(
              emoji: '🔔',
              tint: AppColors.tintYellow,
              label: 'Daily reminder',
              trailing: MizaniaSwitch(
                value: profile.reminderEnabled,
                semanticLabel: 'Daily reminder',
                onChanged: (enabled) => _toggleReminder(context, enabled),
              ),
            ),
            if (profile.reminderEnabled)
              SettingsRow(
                emoji: '⏰',
                tint: AppColors.tintSky,
                label: 'Remind me at',
                value: formatTime(profile.reminderMinutes),
                onTap: () => _pickTime(context, profile.reminderMinutes),
              ),
            SettingsRow(
              emoji: '☁️',
              tint: AppColors.tintSky,
              label: 'Backup & export',
              onTap: () => Navigator.of(context).push(BackupPage.route()),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _toggleReminder(BuildContext context, bool enabled) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = await context.read<SettingsCubit>().reminderToggled(enabled);
    if (!done) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Notifications are off for Mizania. Turn them on in your '
              'phone settings.',
            ),
          ),
        );
    }
  }

  Future<void> _pickTime(BuildContext context, int minutes) async {
    final cubit = context.read<SettingsCubit>();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked != null) {
      await cubit.reminderTimeChanged(picked.hour * 60 + picked.minute);
    }
  }
}

/// 1 -> "1st", 22 -> "22nd", 27 -> "27th".
String ordinalDay(int day) {
  if (day >= 11 && day <= 13) return '${day}th';
  switch (day % 10) {
    case 1:
      return '${day}st';
    case 2:
      return '${day}nd';
    case 3:
      return '${day}rd';
    default:
      return '${day}th';
  }
}

/// 1260 -> "21:00".
String formatTime(int minutesAfterMidnight) {
  final hours = (minutesAfterMidnight ~/ 60).toString().padLeft(2, '0');
  final minutes = (minutesAfterMidnight % 60).toString().padLeft(2, '0');
  return '$hours:$minutes';
}
