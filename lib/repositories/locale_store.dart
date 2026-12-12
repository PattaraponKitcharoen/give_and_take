import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Remembers the picked language on this device, so the login screen is
/// already in it before anyone signs in.
class LocaleStore {
  LocaleStore({Future<Directory> Function()? baseDir})
      : _baseDir = baseDir ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _baseDir;

  Future<File> _file() async =>
      File('${(await _baseDir()).path}/settings/language.txt');

  Future<String?> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return null;
      final code = (await f.readAsString()).trim();
      return code.isEmpty ? null : code;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String code) async {
    try {
      final f = await _file();
      await f.parent.create(recursive: true);
      await f.writeAsString(code);
    } catch (_) {}
  }
}
