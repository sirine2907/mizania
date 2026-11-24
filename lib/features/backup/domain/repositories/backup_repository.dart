abstract class BackupRepository {
  /// Every table as plain JSON-friendly maps.
  Future<Map<String, dynamic>> readAll();

  /// Replaces all the data with [data], all or nothing.
  Future<void> replaceAll(Map<String, dynamic> data);
}
