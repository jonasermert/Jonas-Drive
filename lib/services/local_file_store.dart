import 'package:shared_preferences/shared_preferences.dart';

import '../models/drive_file.dart';

class LocalFileStore {
  static const _key = 'jonas_drive_files_v2';
  static const _legacyKey = 'jonas_drive_files';

  Future<List<DriveFile>> readFiles() async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_key) ?? prefs.getStringList(_legacyKey) ?? [];

    return items.map((json) => DriveFile.fromJson(json)).toList()
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
  }

  Future<void> saveFiles(List<DriveFile> files) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, files.map((file) => file.toJson()).toList());
  }
}
