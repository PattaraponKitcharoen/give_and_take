import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/drafts/drafts_cubit.dart';
import 'package:give_and_take/models/listing_draft.dart';
import 'package:give_and_take/repositories/draft_repository.dart';

void main() {
  late Directory base;
  late Directory picker; // stands in for the image picker's cache folder
  late DraftRepository repo;

  setUp(() async {
    base = await Directory.systemTemp.createTemp('drafts_base');
    picker = await Directory.systemTemp.createTemp('drafts_picker');
    repo = DraftRepository(baseDir: () async => base);
  });

  tearDown(() async {
    await base.delete(recursive: true);
    await picker.delete(recursive: true);
  });

  Future<String> pickedPhoto(String name) async {
    final f = File('${picker.path}/$name');
    await f.writeAsString('photo $name');
    return f.path;
  }

  ListingDraft draft(String id,
          {String title = '', List<DraftImage> images = const [], int t = 1}) =>
      ListingDraft(
        id: id,
        title: title,
        category: 'อื่นๆ (Miscellaneous)',
        condition: 'มือสองสภาพดี',
        coins: '50',
        images: images,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(t * 1000),
      );

  test('no drafts yet gives an empty list', () async {
    expect(await repo.loadDrafts('u1'), isEmpty);
  });

  test('saving copies photos out of the picker cache and keeps every field',
      () async {
    final photo = await pickedPhoto('a.jpg');
    final saved = await repo.saveDraft(
        'u1',
        draft('d1',
            title: 'Lamp', images: [DraftImage(photo, isFromCamera: true)]));

    // The picker's file may vanish (cache cleared); the draft keeps its copy.
    await File(photo).delete();

    final loaded = await repo.loadDrafts('u1');
    expect(loaded, hasLength(1));
    expect(loaded.single, saved);
    expect(loaded.single.title, 'Lamp');
    expect(loaded.single.coins, '50');
    expect(loaded.single.images.single.isFromCamera, isTrue);
    expect(loaded.single.images.single.path, startsWith('${base.path}/'));
    expect(File(loaded.single.images.single.path).readAsStringSync(),
        'photo a.jpg');
  });

  test('saving again replaces the draft and removes dropped photos', () async {
    final first = await repo.saveDraft(
        'u1',
        draft('d1', images: [
          DraftImage(await pickedPhoto('a.jpg')),
          DraftImage(await pickedPhoto('b.jpg')),
        ]));
    final dropped = first.images[1].path;

    // Keep photo a (already in the draft folder), drop b, add c in front.
    await repo.saveDraft(
        'u1',
        draft('d1', title: 'v2', t: 2, images: [
          DraftImage(await pickedPhoto('c.jpg')),
          first.images[0],
        ]));

    final loaded = await repo.loadDrafts('u1');
    expect(loaded, hasLength(1));
    expect(loaded.single.title, 'v2');
    expect(loaded.single.images, hasLength(2));
    expect(loaded.single.images[1].path, first.images[0].path);
    expect(File(dropped).existsSync(), isFalse);
  });

  test('newest first, and each user only sees their own drafts', () async {
    await repo.saveDraft('u1', draft('old', t: 1));
    await repo.saveDraft('u1', draft('new', t: 5));
    await repo.saveDraft('u2', draft('other', t: 9));

    expect((await repo.loadDrafts('u1')).map((d) => d.id), ['new', 'old']);
    expect((await repo.loadDrafts('u2')).map((d) => d.id), ['other']);
  });

  test('delete removes the draft and its photo folder', () async {
    final saved = await repo.saveDraft(
        'u1', draft('d1', images: [DraftImage(await pickedPhoto('a.jpg'))]));
    await repo.saveDraft('u1', draft('d2'));

    await repo.deleteDraft('u1', 'd1');

    expect((await repo.loadDrafts('u1')).map((d) => d.id), ['d2']);
    expect(File(saved.images.single.path).parent.existsSync(), isFalse);
  });

  test('a photo deleted from disk is left out instead of breaking the draft',
      () async {
    final saved = await repo.saveDraft(
        'u1', draft('d1', images: [DraftImage(await pickedPhoto('a.jpg'))]));
    await File(saved.images.single.path).delete();

    expect((await repo.loadDrafts('u1')).single.images, isEmpty);
  });

  test('a corrupt drafts file reads as no drafts', () async {
    final index = File('${base.path}/drafts/u1/drafts.json');
    await index.create(recursive: true);
    await index.writeAsString('{not json');
    expect(await repo.loadDrafts('u1'), isEmpty);
  });

  group('DraftsCubit', () {
    test('load, save and delete keep the list in step with disk', () async {
      final cubit = DraftsCubit(draftRepository: repo, userId: 'u1');
      await cubit.load();
      expect(cubit.state.loaded, isTrue);
      expect(cubit.state.drafts, isEmpty);

      expect(await cubit.save(draft('d1', t: 1)), isTrue);
      expect(await cubit.save(draft('d2', t: 2)), isTrue);
      expect(cubit.state.drafts.map((d) => d.id), ['d2', 'd1']);

      // Saving d1 again moves it to the top.
      await cubit.save(draft('d1', title: 'edited', t: 3));
      expect(cubit.state.drafts.map((d) => d.id), ['d1', 'd2']);
      expect(cubit.state.drafts.first.title, 'edited');

      await cubit.delete('d2');
      expect(cubit.state.drafts.map((d) => d.id), ['d1']);
      expect((await repo.loadDrafts('u1')).map((d) => d.id), ['d1']);
      await cubit.close();
    });

    test('save reports failure instead of throwing', () async {
      final cubit = DraftsCubit(
          draftRepository: repo, userId: 'u1');
      final broken = draft('d1',
          images: [const DraftImage('/no/such/photo.jpg')]);
      expect(await cubit.save(broken), isFalse);
      expect(cubit.state.drafts, isEmpty);
      await cubit.close();
    });
  });
}
