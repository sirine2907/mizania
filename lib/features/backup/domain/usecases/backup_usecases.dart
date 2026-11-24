import 'dart:convert';

import 'package:intl/intl.dart';

import '../repositories/backup_repository.dart';

/// Thrown when a file isn't a Mizania backup, or is from a newer app.
class BadBackupException implements Exception {
  final String message;

  const BadBackupException(this.message);

  @override
  String toString() => message;
}

/// Everything in one JSON text, to keep somewhere safe (Drive, email...).
class CreateBackup {
  final BackupRepository repository;
  final DateTime Function() clock;

  CreateBackup(this.repository, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  /// Version of the file layout, not of the database. Goes up only if the
  /// JSON itself changes shape.
  static const int formatVersion = 1;

  Future<String> call() async {
    final data = await repository.readAll();
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'mizania',
      'format': formatVersion,
      'createdAt': clock().toIso8601String(),
      ...data,
    });
  }
}

/// Replaces all the data on the phone with a backup file.
class RestoreBackup {
  final BackupRepository repository;

  RestoreBackup(this.repository);

  Future<void> call(String json) async {
    Map<String, dynamic> data;
    try {
      data = jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      throw const BadBackupException("This file isn't a Mizania backup.");
    }

    if (data['app'] != 'mizania') {
      throw const BadBackupException("This file isn't a Mizania backup.");
    }
    final format = data['format'];
    if (format is! int || format > CreateBackup.formatVersion) {
      throw const BadBackupException(
        'This backup comes from a newer Mizania. Update the app first.',
      );
    }

    try {
      await repository.replaceAll(data);
    } catch (_) {
      throw const BadBackupException(
        'This backup is damaged, nothing was changed.',
      );
    }
  }
}

/// Every transaction as a CSV file that opens in Excel or Google Sheets.
class ExportTransactionsCsv {
  final BackupRepository repository;

  ExportTransactionsCsv(this.repository);

  Future<String> call() async {
    final data = await repository.readAll();
    final categories = {
      for (final c in data['categories'] as List<dynamic>)
        c['id'] as String: c['name'] as String,
    };
    final transactions =
        (data['transactions'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .toList()
          ..sort(
            (a, b) => (a['date'] as String).compareTo(b['date'] as String),
          );

    final lines = <String>['Date,Title,Category,Type,Amount (DT)'];
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    for (final t in transactions) {
      final amount = t['amount'] as int;
      lines.add(
        [
          dateFormat.format(DateTime.parse(t['date'] as String)),
          _cell(t['title'] as String),
          _cell(categories[t['categoryId']] ?? ''),
          amount < 0 ? 'Expense' : 'Income',
          dinars(amount),
        ].join(','),
      );
    }
    return '${lines.join('\n')}\n';
  }

  /// Millimes as dinars with a dot, so spreadsheets read it as a number:
  /// -18750 -> "-18.750".
  static String dinars(int millimes) {
    final sign = millimes < 0 ? '-' : '';
    final value = millimes.abs();
    final rest = (value % 1000).toString().padLeft(3, '0');
    return '$sign${value ~/ 1000}.$rest';
  }

  /// Quotes a cell when it has a comma, a quote or a new line.
  static String _cell(String text) {
    final needsQuotes =
        text.contains(',') || text.contains('"') || text.contains('\n');
    if (!needsQuotes) return text;
    return '"${text.replaceAll('"', '""')}"';
  }
}
