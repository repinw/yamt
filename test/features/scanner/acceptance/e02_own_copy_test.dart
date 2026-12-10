import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';

import 'draft_harness.dart';

void main() {
  test(
    'E2: the draft keeps its own copy when the originals are gone',
    () async {
      final root = await tempRoot();
      final a = await writePhoto('a.jpg', 'PHOTO-A');
      final b = await writePhoto('b.jpg', 'PHOTO-B');
      final store = ReceiptDraftRepository(root: root);

      final draft = await store.create(
        uid: 'u1',
        sourcePaths: [a, b],
        takenAt: DateTime(2026, 12, 9, 14, 30),
      );
      File(a).deleteSync();
      File(b).deleteSync();

      for (final reader in [store, ReceiptDraftRepository(root: root)]) {
        final read = await onlyDraft(reader, 'u1');
        expect(read.id, draft.id);
        expect(read.filePaths, hasLength(2));
        expect(read.filePaths, isNot(contains(a)));
        expect(read.filePaths.map(readText).toList(), ['PHOTO-A', 'PHOTO-B']);
      }
    },
  );

  test('E2: a PDF is copied too', () async {
    final root = await tempRoot();
    final pdf = await writePhoto('beleg.pdf', '%PDF-fake');
    final store = ReceiptDraftRepository(root: root);

    await store.create(
      uid: 'u1',
      sourcePaths: [pdf],
      takenAt: DateTime(2026, 12, 9),
    );
    File(pdf).deleteSync();

    final read = await onlyDraft(ReceiptDraftRepository(root: root), 'u1');
    expect(read.filePaths.single.endsWith('.pdf'), isTrue);
    expect(readText(read.filePaths.single), '%PDF-fake');
  });
}
