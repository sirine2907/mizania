import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/files/file_share.dart';
import '../../profile/domain/usecases/sync_reminder.dart';
import '../../profile/domain/usecases/watch_profile.dart';
import '../domain/usecases/backup_usecases.dart';

enum BackupStatus { idle, working, done, failed }

class BackupState extends Equatable {
  final BackupStatus status;

  /// What to tell the user once it's done or failed.
  final String message;

  const BackupState({this.status = BackupStatus.idle, this.message = ''});

  @override
  List<Object?> get props => [status, message];
}

class BackupCubit extends Cubit<BackupState> {
  final CreateBackup createBackup;
  final RestoreBackup restoreBackup;
  final ExportTransactionsCsv exportCsv;
  final FileShare files;
  final WatchProfile watchProfile;
  final SyncReminder syncReminder;
  final DateTime Function() clock;

  BackupCubit({
    required this.createBackup,
    required this.restoreBackup,
    required this.exportCsv,
    required this.files,
    required this.watchProfile,
    required this.syncReminder,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const BackupState());

  String get _today => DateFormat('yyyy-MM-dd').format(clock());

  Future<void> saveBackup() {
    return _run('Backup ready to save', () async {
      final json = await createBackup();
      await files.shareText('mizania-backup-$_today.json', json);
    });
  }

  Future<void> exportTransactions() {
    return _run('Transactions exported', () async {
      final csv = await exportCsv();
      await files.shareText('mizania-transactions-$_today.csv', csv);
    });
  }

  /// Does nothing when the picker is closed without a file.
  Future<void> restore() async {
    emit(const BackupState(status: BackupStatus.working));
    try {
      final json = await files.pickText(extensions: ['json']);
      if (json == null) {
        emit(const BackupState());
        return;
      }
      await restoreBackup(json);
      await _rescheduleReminder();
      emit(
        const BackupState(
          status: BackupStatus.done,
          message: 'Backup restored',
        ),
      );
    } on BadBackupException catch (error) {
      emit(BackupState(status: BackupStatus.failed, message: error.message));
    } catch (_) {
      emit(
        const BackupState(
          status: BackupStatus.failed,
          message: "Couldn't open that file.",
        ),
      );
    }
  }

  Future<void> _run(String doneMessage, Future<void> Function() work) async {
    emit(const BackupState(status: BackupStatus.working));
    try {
      await work();
      emit(BackupState(status: BackupStatus.done, message: doneMessage));
    } catch (_) {
      emit(
        const BackupState(
          status: BackupStatus.failed,
          message: 'Something went wrong. Try again.',
        ),
      );
    }
  }

  /// The restored profile may have another reminder time.
  Future<void> _rescheduleReminder() async {
    try {
      final profile = await watchProfile().first;
      if (profile != null) await syncReminder(profile);
    } catch (_) {
      // Scheduled again on the next launch anyway
    }
  }
}
