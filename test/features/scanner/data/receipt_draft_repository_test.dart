import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/data/receipt_draft_directory.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';

import '../acceptance/draft_harness.dart';

void main() {
  late Directory root;
  late ReceiptDraftRepository repository;

  setUp(() async {
    root = await tempRoot();
    repository = ReceiptDraftRepository(root: root);
  });

  Future<String> make(String uid, DateTime takenAt, [String body = 'A']) async {
    final photo = await writePhoto('a.jpg', body);
    return (await repository.create(
      uid: uid,
      sourcePaths: [photo],
      takenAt: takenAt,
    )).id;
  }

  test('create copies the files in order and loads the draft', () async {
    final a = await writePhoto('a.jpg', 'A');
    final b = await writePhoto('b.pdf', 'B');
    final draft = await repository.create(
      uid: 'u1',
      sourcePaths: [a, b],
      takenAt: DateTime(2026, 12, 9, 14, 30),
    );

    expect(draft.filePaths.map(readText), ['A', 'B']);
    expect(draft.filePaths, isNot(contains(a)));
    expect(draft.filePaths.last.endsWith('.pdf'), isTrue);
    expect(draft.takenAt, DateTime(2026, 12, 9, 14, 30));
    expect(draft.receipt, isNull);
    expect(draft.unreadable, isFalse);
    final loaded = await repository.load(draft.id);
    expect(loaded?.id, draft.id);
    expect(await repository.load('missing'), isNull);
  });

  test('a failed create leaves no draft behind', () async {
    await expectLater(
      repository.create(
        uid: 'u1',
        sourcePaths: ['/does/not/exist.jpg'],
        takenAt: DateTime(2026, 12, 9),
      ),
      throwsA(anything),
    );

    expect(await draftsOf(repository, 'u1'), isEmpty);
  });

  test('list is ordered by the time the receipt was taken', () async {
    final late = await make('u1', DateTime(2026, 12, 9));
    final early = await make('u1', DateTime(2026, 12, 7));
    final middle = await make('u1', DateTime(2026, 12, 8));

    final ids = (await draftsOf(repository, 'u1')).map((d) => d.id).toList();

    expect(ids, [early, middle, late]);
  });

  test('discard deletes the draft and all its files', () async {
    final id = await make('u1', DateTime(2026, 12, 9));
    await keepAnalysis(repository, id, sampleReceipt(draftId: id));
    await repository.markItemsSaved(id, {'l1'});

    await repository.discard(id);

    expect(await draftsOf(repository, 'u1'), isEmpty);
    expect(await repository.load(id), isNull);
    expect(root.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('finish ends the draft and keeps its files', () async {
    final id = await make('u1', DateTime(2026, 12, 9));
    final photos = (await repository.load(id))!.filePaths;

    await repository.finish(id);

    expect(await draftsOf(repository, 'u1'), isEmpty);
    expect(await repository.load(id), isNull);
    expect(photos.map(readText), ['A']);
  });

  test('writes run in order, also when not awaited one by one', () async {
    final id = await make('u1', DateTime(2026, 12, 9));
    final base = sampleReceipt(draftId: id);

    await Future.wait([
      for (var i = 1; i <= 8; i++)
        repository.saveReview(id, base.copyWith(storeName: 'Store $i')),
      repository.markItemsSaved(id, {'l1'}),
      repository.markItemsSaved(id, {'l2'}),
    ]);

    final draft = await repository.load(id);
    expect(draft!.receipt!.storeName, 'Store 8');
    expect(draft.savedLineIds, {'l1', 'l2'});
  });

  test(
    'a state file that cannot be read lists the draft as unreadable',
    () async {
      final id = await make('u1', DateTime(2026, 12, 9), 'PHOTO');
      await keepAnalysis(repository, id, sampleReceipt(draftId: id));
      for (final file in root.listSync(recursive: true).whereType<File>()) {
        if (file.readAsStringSync() != 'PHOTO') {
          file.writeAsStringSync('{ broken');
        }
      }

      final drafts = await draftsOf(ReceiptDraftRepository(root: root), 'u1');

      expect(drafts, hasLength(1));
      expect(drafts.single.unreadable, isTrue);
      expect(drafts.single.receipt, isNull);
      expect(drafts.single.savedLineIds, isEmpty);
      expect(drafts.single.filePaths.map(readText), ['PHOTO']);
    },
  );

  test(
    'E14: a receipt.json that cannot be read keeps the saved lines of a '
    'partial save: unreadable, but savedLineIds and aliasLineIds intact',
    () async {
      final id = await make('u1', DateTime(2026, 12, 9), 'PHOTO');
      await keepAnalysis(repository, id, sampleReceipt(draftId: id));
      await repository.markItemsSaved(id, {'l1', 'l2', 'l3'});
      await repository.markAliasesSaved(id, {'l1', 'l2'});
      for (final file in root.listSync(recursive: true).whereType<File>()) {
        if (file.path.endsWith('receipt.json')) {
          file.writeAsStringSync('{ broken');
        }
      }

      final drafts = await draftsOf(ReceiptDraftRepository(root: root), 'u1');

      expect(drafts, hasLength(1));
      expect(drafts.single.unreadable, isTrue);
      expect(drafts.single.receipt, isNull);
      expect(drafts.single.savedLineIds, {'l1', 'l2', 'l3'});
      expect(drafts.single.aliasLineIds, {'l1', 'l2'});
      expect(drafts.single.filePaths.map(readText), ['PHOTO']);
      final loaded = await ReceiptDraftRepository(root: root).load(id);
      expect(loaded!.savedLineIds, {'l1', 'l2', 'l3'});
    },
  );

  test(
    'every account sees only its own drafts, whatever its uid looks like',
    () async {
      final mine = await make('../evil/uid', DateTime(2026, 12, 9));
      final theirs = await make('u2', DateTime(2026, 12, 9));

      expect((await draftsOf(repository, '../evil/uid')).map((d) => d.id), [
        mine,
      ]);
      expect((await draftsOf(repository, 'u2')).map((d) => d.id), [theirs]);
      expect(await draftsOf(repository, 'u3'), isEmpty);
      expect(
        root.listSync().map((e) => e.path.split('/').last),
        hasLength(2),
        reason: 'the uid must not leave the root directory',
      );
    },
  );

  test(
    'a write to a missing draft changes nothing and does not throw',
    () async {
      await repository.saveReview('missing', sampleReceipt(draftId: 'missing'));
      await keepAnalysis(repository, 'missing', sampleReceipt());
      await repository.markItemsSaved('missing', {'l1'});
      await repository.discard('missing');
      await repository.finish('missing');

      expect(root.listSync(recursive: true), isEmpty);
    },
  );

  test('watch delivers the drafts again after every change', () async {
    final seen = <int>[];
    final sub = repository.watch('u1').listen((d) => seen.add(d.length));
    addTearDown(sub.cancel);
    await eventually(() async => seen, (s) => s.isNotEmpty);

    final id = await make('u1', DateTime(2026, 12, 9));
    await eventually(() async => seen, (s) => s.last == 1);
    await repository.discard(id);
    await eventually(() async => seen, (s) => s.last == 0);

    expect(seen.first, 0);
    expect(seen.last, 0);
    expect(seen, contains(1));
  });

  test('saved item lines and alias lines are kept apart', () async {
    final id = await make('u1', DateTime(2026, 12, 9));

    await repository.markItemsSaved(id, {'l1', 'l2'});
    await repository.markAliasesSaved(id, {'l1'});

    final draft = (await repository.load(id))!;
    expect(draft.savedLineIds, {'l1', 'l2'});
    expect(draft.aliasLineIds, {'l1'});
  });

  test('shared products are kept in shared_products.json, apart from the '
      'others', () async {
    final id = await make('u1', DateTime(2026, 12, 9));

    await repository.markProductsShared(id, {'l1': 'g1'});
    await repository.markProductsShared(id, {'l2': 'g2'});
    await repository.markItemsSaved(id, {'l3'});

    final draft = (await ReceiptDraftRepository(root: root).load(id))!;
    expect(draft.sharedProducts, {'l1': 'g1', 'l2': 'g2'});
    expect(draft.savedLineIds, {'l3'});
    expect(draft.aliasLineIds, isEmpty);
    final file = root
        .listSync(recursive: true)
        .whereType<File>()
        .singleWhere((f) => f.path.endsWith('shared_products.json'));
    expect(file.readAsStringSync(), contains('l1'));
  });

  test('a line that is marked again keeps the newest product', () async {
    final id = await make('u1', DateTime(2026, 12, 9));

    await repository.markProductsShared(id, {'l1': 'g1', 'l2': 'g2'});
    await repository.markProductsShared(id, {'l1': 'g3'});

    expect((await repository.load(id))!.sharedProducts, {
      'l1': 'g3',
      'l2': 'g2',
    });
  });

  for (final entry in {
    'a list': '["l1"]',
    'a non-string value': '{"l1": 5}',
  }.entries) {
    test('a shared_products.json holding ${entry.key} reads as unreadable, '
        'the other marks stay', () async {
      final id = await make('u1', DateTime(2026, 12, 9));
      await repository.markItemsSaved(id, {'l1'});
      await repository.markProductsShared(id, {'l1': 'g1'});
      root
          .listSync(recursive: true)
          .whereType<File>()
          .singleWhere((f) => f.path.endsWith('shared_products.json'))
          .writeAsStringSync(entry.value);

      final draft = (await ReceiptDraftRepository(root: root).load(id))!;

      expect(draft.unreadable, isTrue);
      expect(draft.sharedProducts, isEmpty);
      expect(draft.savedLineIds, {'l1'});
    });
  }

  test(
    'a draft without shared_products.json reads with no shared products',
    () async {
      final id = await make('u1', DateTime(2026, 12, 9));
      await repository.markItemsSaved(id, {'l1'});

      final draft = (await repository.load(id))!;

      expect(draft.sharedProducts, isEmpty);
      expect(draft.unreadable, isFalse);
      expect(draft.savedLineIds, {'l1'});
    },
  );

  test('a run that finishes after a newer one started is dropped', () async {
    final id = await make('u1', DateTime(2026, 12, 9));
    final base = sampleReceipt(draftId: id);
    final runA = repository.beginAnalysis(id);
    final runB = repository.beginAnalysis(id);

    await repository.saveAnalysis(id, runB, base.copyWith(storeName: 'B'));
    await repository.saveReview(id, base.copyWith(storeName: 'B reviewed'));
    await repository.saveAnalysis(id, runA, base.copyWith(storeName: 'A'));

    expect((await repository.load(id))!.receipt!.storeName, 'B reviewed');
  });

  test('the latest run saves its result', () async {
    final id = await make('u1', DateTime(2026, 12, 9));
    final run = repository.beginAnalysis(id);

    await repository.saveAnalysis(id, run, sampleReceipt(draftId: id));

    expect((await repository.load(id))!.receipt!.storeName, 'REWE');
  });

  test('a draft still being copied is swept and never lists', () async {
    final unfinished = Directory(
      '${root.path}/u1/${ReceiptDraftDirectory.nameOf('abc', DateTime(2026, 12, 9))}.tmp',
    )..createSync(recursive: true);
    File('${unfinished.path}/page_000.jpg').writeAsStringSync('half');
    final fresh = ReceiptDraftRepository(root: root);

    expect(await draftsOf(fresh, 'u1'), isEmpty);

    expect(unfinished.existsSync(), isFalse);
  });

  test('a discard that a kill stopped does not list the draft again', () async {
    final id = await make('u1', DateTime(2026, 12, 9));
    final directory = root
        .listSync(recursive: true)
        .whereType<Directory>()
        .firstWhere((d) => d.path.endsWith('_$id'));
    // What a discard does first; the kill comes before it deletes.
    directory.renameSync('${directory.path}.trash');

    final fresh = ReceiptDraftRepository(root: root);

    expect(await draftsOf(fresh, 'u1'), isEmpty);
    expect(await fresh.load(id), isNull);
    expect(Directory('${directory.path}.trash').existsSync(), isFalse);
  });
}
