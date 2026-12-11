import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/listing_draft.dart';

/// Keeps unposted listings on this device only:
///
///   <app documents>/drafts/<uid>/drafts.json      the list of drafts
///   <app documents>/drafts/<uid>/<draftId>/...    each draft's photos
///
/// Photos are copied in, because the picker's cropped files sit in the cache
/// folder, which the OS may clear at any time.
class DraftRepository {
  DraftRepository({Future<Directory> Function()? baseDir})
      : _baseDir = baseDir ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _baseDir;

  Future<Directory> _userDir(String uid) async =>
      Directory('${(await _baseDir()).path}/drafts/$uid');

  Future<File> _indexFile(String uid) async =>
      File('${(await _userDir(uid)).path}/drafts.json');

  Future<Directory> _draftDir(String uid, String draftId) async =>
      Directory('${(await _userDir(uid)).path}/$draftId');

  /// Newest first. Photos whose file is gone are left out.
  Future<List<ListingDraft>> loadDrafts(String uid) async {
    final index = await _indexFile(uid);
    if (!await index.exists()) return [];
    final List<dynamic> raw;
    try {
      raw = jsonDecode(await index.readAsString()) as List<dynamic>;
    } on FormatException {
      return [];
    }
    final drafts = <ListingDraft>[];
    for (final json in raw.cast<Map<String, dynamic>>()) {
      final folder = (await _draftDir(uid, json['id'] as String)).path;
      final draft = ListingDraft.fromJson(json, folder);
      drafts.add(draft.copyWith(
          images: draft.images.where((i) => File(i.path).existsSync()).toList()));
    }
    drafts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return drafts;
  }

  /// Adds the draft, or replaces the one with the same id. Returns it with
  /// its photo paths pointing into the draft's own folder.
  Future<ListingDraft> saveDraft(String uid, ListingDraft draft) async {
    final folder = await _draftDir(uid, draft.id);
    await folder.create(recursive: true);

    final kept = <DraftImage>[];
    for (var i = 0; i < draft.images.length; i++) {
      final image = draft.images[i];
      if (File(image.path).parent.path == folder.path) {
        kept.add(image);
        continue;
      }
      final ext = image.path.contains('.') ? image.path.split('.').last : 'jpg';
      final name = '${DateTime.now().microsecondsSinceEpoch}_$i.$ext';
      final copy = await File(image.path).copy('${folder.path}/$name');
      kept.add(DraftImage(copy.path, isFromCamera: image.isFromCamera));
    }

    // Photos removed from the draft since the last save.
    final keep = kept.map((i) => i.path).toSet();
    await for (final entity in folder.list()) {
      if (entity is File && !keep.contains(entity.path)) {
        await entity.delete();
      }
    }

    final saved = draft.copyWith(images: kept);
    final drafts = await loadDrafts(uid)
      ..removeWhere((d) => d.id == draft.id)
      ..insert(0, saved);
    await _writeIndex(uid, drafts);
    return saved;
  }

  Future<void> deleteDraft(String uid, String draftId) async {
    final drafts = await loadDrafts(uid)
      ..removeWhere((d) => d.id == draftId);
    await _writeIndex(uid, drafts);
    final folder = await _draftDir(uid, draftId);
    if (await folder.exists()) await folder.delete(recursive: true);
  }

  Future<void> _writeIndex(String uid, List<ListingDraft> drafts) async {
    final index = await _indexFile(uid);
    await index.parent.create(recursive: true);
    await index.writeAsString(jsonEncode([for (final d in drafts) d.toJson()]));
  }
}
