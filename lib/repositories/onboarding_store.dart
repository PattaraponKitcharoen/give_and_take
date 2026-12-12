import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Remembers, per account on this device, which first-time guides were
/// already shown (the welcome pages and each tip). Kept on the device
/// only: nothing goes to Firestore.
class OnboardingStore {
  OnboardingStore({Future<Directory> Function()? baseDir})
      : _baseDir = baseDir ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _baseDir;

  Future<File> _file(String uid) async =>
      File('${(await _baseDir()).path}/onboarding/$uid.txt');

  Future<Set<String>> read(String uid) async {
    try {
      final f = await _file(uid);
      if (!await f.exists()) return {};
      return (await f.readAsLines())
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> write(String uid, Set<String> seen) async {
    try {
      final f = await _file(uid);
      await f.parent.create(recursive: true);
      await f.writeAsString(seen.join('\n'));
    } catch (_) {}
  }
}
