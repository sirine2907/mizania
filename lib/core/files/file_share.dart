import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Sending a file out of the app and picking one in. Behind an interface
/// so tests don't need the real share sheet or file picker.
abstract class FileShare {
  /// Writes [content] to a temporary file called [fileName] and opens the
  /// share sheet with it (Drive, Gmail, WhatsApp...).
  Future<void> shareText(String fileName, String content);

  /// Lets the user pick a file and returns its text, or null if they
  /// closed the picker.
  Future<String?> pickText({List<String>? extensions});
}

class PlatformFileShare implements FileShare {
  @override
  Future<void> shareText(String fileName, String content) async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/$fileName');
    await file.writeAsString(content);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], subject: fileName),
    );
  }

  @override
  Future<String?> pickText({List<String>? extensions}) async {
    final file = await FilePicker.pickFile(
      type: extensions == null ? FileType.any : FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return utf8.decode(bytes);
  }
}
