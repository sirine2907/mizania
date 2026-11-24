import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/files/file_share.dart';
import 'package:mizania/features/backup/data/datasources/backup_local_data_source.dart';
import 'package:mizania/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:mizania/features/backup/domain/usecases/backup_usecases.dart';
import 'package:mizania/features/backup/presentation/backup_cubit.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/usecases/sync_reminder.dart';
import 'package:mizania/features/profile/domain/usecases/watch_profile.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/figma_seed.dart';
import '../../helpers/test_database.dart';

/// Remembers what was shared and returns [picked] when asked for a file.
class FakeFileShare implements FileShare {
  final shared = <String, String>{};
  String? picked;

  @override
  Future<void> shareText(String fileName, String content) async {
    shared[fileName] = content;
  }

  @override
  Future<String?> pickText({List<String>? extensions}) async => picked;
}

BackupRepositoryImpl repositoryFor(AppDatabase db) {
  return BackupRepositoryImpl(BackupLocalDataSource(db));
}

/// A phone with a bit of everything on it.
Future<void> seedEverything(AppDatabase db) async {
  await seedFigmaBudgets(db);
  await seedFigmaGoals(db);
  await seedFigmaSeasonal(db);
  await seedFigmaKredi(db);
}

void main() {
  late AppDatabase phone;
  late AppDatabase newPhone;

  setUp(() async {
    phone = createTestDatabase();
    newPhone = createTestDatabase();
    await seedEverything(phone);
  });

  tearDown(() async {
    await phone.close();
    await newPhone.close();
  });

  test('a backup restored on another phone gives the same data', () async {
    final json = await CreateBackup(repositoryFor(phone))();
    await RestoreBackup(repositoryFor(newPhone))(json);

    expect(
      await repositoryFor(newPhone).readAll(),
      await repositoryFor(phone).readAll(),
    );
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    expect(decoded['app'], 'mizania');
    expect(decoded['transactions'], hasLength(6));
  });

  test('restoring replaces what was there before', () async {
    await seedFigmaStats(newPhone);
    final json = await CreateBackup(repositoryFor(phone))();

    await RestoreBackup(repositoryFor(newPhone))(json);

    final data = await repositoryFor(newPhone).readAll();
    expect(data['transactions'], hasLength(6));
    expect((data['profile'] as Map)['paydayDay'], 27);
  });

  test('refuses files that are not Mizania backups', () async {
    final restore = RestoreBackup(repositoryFor(newPhone));

    expect(() => restore('not json'), throwsA(isA<BadBackupException>()));
    expect(
      () => restore(jsonEncode({'app': 'other', 'format': 1})),
      throwsA(isA<BadBackupException>()),
    );
    expect(
      () => restore(jsonEncode({'app': 'mizania', 'format': 99})),
      throwsA(isA<BadBackupException>()),
    );
  });

  test('a damaged backup changes nothing', () async {
    final before = await repositoryFor(phone).readAll();
    final json = await CreateBackup(repositoryFor(phone))();
    final damaged = jsonDecode(json) as Map<String, dynamic>;
    // A transaction without its amount
    (damaged['transactions'] as List).add({'id': 999, 'title': 'Broken'});

    await expectLater(
      RestoreBackup(repositoryFor(phone))(jsonEncode(damaged)),
      throwsA(isA<BadBackupException>()),
    );

    expect(await repositoryFor(phone).readAll(), before);
  });

  test('CSV has one line per transaction, oldest first', () async {
    final csv = await ExportTransactionsCsv(repositoryFor(phone))();
    final lines = csv.trim().split('\n');

    expect(lines.first, 'Date,Title,Category,Type,Amount (DT)');
    expect(lines, hasLength(7));
    expect(lines[1], '2025-10-20 00:00,Café,Café,Expense,-50.000');
    expect(ExportTransactionsCsv.dinars(-18750), '-18.750');
    expect(ExportTransactionsCsv.dinars(1800000), '1800.000');
  });

  group('cubit', () {
    late FakeFileShare files;
    late FakeReminderScheduler reminders;

    BackupCubit buildCubit(AppDatabase db) {
      final backups = repositoryFor(db);
      return BackupCubit(
        createBackup: CreateBackup(backups, clock: () => figmaToday),
        restoreBackup: RestoreBackup(backups),
        exportCsv: ExportTransactionsCsv(backups),
        files: files,
        watchProfile: WatchProfile(
          ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
        ),
        syncReminder: SyncReminder(reminders),
        clock: () => figmaToday,
      );
    }

    setUp(() {
      files = FakeFileShare();
      reminders = FakeReminderScheduler();
    });

    test('saving a backup shares a dated JSON file', () async {
      final cubit = buildCubit(phone);
      await cubit.saveBackup();

      expect(cubit.state.status, BackupStatus.done);
      expect(files.shared.keys, ['mizania-backup-2025-10-30.json']);
      await cubit.close();
    });

    test('restoring a picked file', () async {
      files.picked = await CreateBackup(repositoryFor(phone))();
      final cubit = buildCubit(newPhone);

      await cubit.restore();

      expect(cubit.state.status, BackupStatus.done);
      expect(cubit.state.message, 'Backup restored');
      expect(
        (await repositoryFor(newPhone).readAll())['transactions'],
        hasLength(6),
      );
      await cubit.close();
    });

    test('closing the picker does nothing', () async {
      final cubit = buildCubit(newPhone);
      await cubit.restore();
      expect(cubit.state.status, BackupStatus.idle);
      await cubit.close();
    });

    test('a wrong file says why', () async {
      files.picked = '{"hello": 1}';
      final cubit = buildCubit(newPhone);

      await cubit.restore();

      expect(cubit.state.status, BackupStatus.failed);
      expect(cubit.state.message, "This file isn't a Mizania backup.");
      await cubit.close();
    });
  });
}
