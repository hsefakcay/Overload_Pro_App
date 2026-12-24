import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Files the app keeps in its documents directory.
///
/// The database stores paths relative to that directory: on iOS its
/// absolute path changes between app updates.
class AppFiles {
  AppFiles(this.documentsPath);

  final String documentsPath;

  static Future<AppFiles> create() async =>
      AppFiles((await getApplicationDocumentsDirectory()).path);

  /// Absolute file for a stored relative [path].
  File resolve(String path) => File('$documentsPath/$path');

  /// Copies [source] into `profile/` and returns its relative path.
  Future<String> saveProfilePhoto(File source) async {
    final extension = source.path.contains('.')
        ? source.path.substring(source.path.lastIndexOf('.'))
        : '.jpg';
    final relative = 'profile/${const Uuid().v4()}$extension';
    final target = resolve(relative);
    await target.parent.create(recursive: true);
    await source.copy(target.path);
    return relative;
  }

  /// Deletes a file saved earlier; missing files are ignored.
  Future<void> delete(String relativePath) async {
    final file = resolve(relativePath);
    if (file.existsSync()) await file.delete();
  }
}
