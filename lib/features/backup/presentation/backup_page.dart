import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/settings_list.dart';
import '../../../injection_container.dart';
import 'backup_cubit.dart';

/// Backup & export, opened from Me.
class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const BackupPage());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BackupCubit>(),
      child: const BackupView(),
    );
  }
}

class BackupView extends StatelessWidget {
  const BackupView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BackupCubit>();
    final working =
        context.watch<BackupCubit>().state.status == BackupStatus.working;

    return BlocListener<BackupCubit, BackupState>(
      listenWhen: (before, now) => before.status != now.status,
      listener: (context, state) {
        final done = state.status == BackupStatus.done;
        final failed = state.status == BackupStatus.failed;
        if (!done && !failed) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.message)));
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              const PageHeader(
                title: 'Backup & export',
                subtitle: 'Your data only lives on this phone',
                showBack: true,
              ),
              const SizedBox(height: 18),
              Text(
                'Mizania has no account and no server. Save a backup now and '
                'then (to Drive, your email...) so a lost or new phone '
                "doesn't mean a lost history.",
                style: AppTextStyles.bodyRegular.copyWith(
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 18),
              AbsorbPointer(
                absorbing: working,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: working ? 0.5 : 1,
                  child: SettingsGroup(
                    children: [
                      SettingsRow(
                        emoji: '☁️',
                        tint: AppColors.tintSky,
                        label: 'Save a backup',
                        onTap: cubit.saveBackup,
                      ),
                      SettingsRow(
                        emoji: '📥',
                        tint: AppColors.tintViolet,
                        label: 'Restore a backup',
                        onTap: () => _confirmRestore(context),
                      ),
                      SettingsRow(
                        emoji: '📊',
                        tint: AppColors.tintMint,
                        label: 'Export transactions (CSV)',
                        onTap: cubit.exportTransactions,
                      ),
                    ],
                  ),
                ),
              ),
              if (working) ...[
                const SizedBox(height: 24),
                const Center(
                  child: CircularProgressIndicator(color: AppColors.violet),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore a backup?'),
        content: const Text(
          'Everything on this phone is replaced by what is in the backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Pick the file'),
          ),
        ],
      ),
    );
    if (yes == true) await cubit.restore();
  }
}
