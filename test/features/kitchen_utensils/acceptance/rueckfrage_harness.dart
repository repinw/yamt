// Shared setup of the acceptance tests of "Rückfrage vor Datenverlust"
// (lib/features/kitchen_utensils/CRITERIA.md, D1 and D2). The expectations
// live in the test files; this file drives the page and the sheets.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';

import 'acceptance_harness.dart';

/// The name of the utensil of the D tests.
const potName = 'Topf 24 cm';

/// The ways out of a sheet.
enum Way { close, scrim, back, drag }

/// Seeds "Topf 24 cm", 850 g, with [imagePath] when given.
Future<void> seedPot24(
  WidgetTester tester,
  Setup setup, {
  String? imagePath,
}) async {
  final store = FirestoreKitchenUtensilStore(
    firestore: setup.firestore,
    cipher: setup.cipher,
  );
  await tester.runAsync(
    () => store.upsert(
      householdId: householdId,
      utensilId: 'pot-24',
      data: {
        'id': 'pot-24',
        'name': potName,
        'weight_grams': 850,
        'image_storage_path': ?imagePath,
        'created_at': '2026-04-01T10:00:00.000Z',
        'updated_at': '2026-04-01T10:00:00.000Z',
      },
    ),
  );
}

/// The stored utensils, decrypted.
Future<List<Map<String, dynamic>>> stored(
  WidgetTester tester,
  Setup setup,
) async => (await tester.runAsync(setup.storedUtensils))!;

/// Opens the menu of the first card and taps [action].
Future<void> cardMenu(WidgetTester tester, String action) async {
  await tester.tap(
    find.byWidgetPredicate((widget) => widget is PopupMenuButton).first,
  );
  await settle(tester, seconds: 1);
  await tester.tap(find.text(action));
  await settle(tester, seconds: 1);
}

/// Leaves the top sheet by [way]. Every sheet has an X (#1040 Decision X), so
/// a missing X fails the test.
Future<bool> leaveBy(WidgetTester tester, Way way) async {
  switch (way) {
    case Way.close:
      final close = find.byKey(AppSheet.closeKey);
      expect(
        close,
        findsWidgets,
        reason: 'the sheet has no X (AppSheet.closeKey)',
      );
      await tester.tap(close.last);
    case Way.scrim:
      await tester.tapAt(const Offset(5, 5));
    case Way.back:
      await tester.binding.handlePopRoute();
    case Way.drag:
      final handle = find.byKey(AppSheet.handleKey);
      final from = handle.evaluate().isNotEmpty
          ? tester.getCenter(handle.last)
          : tester.getRect(find.byType(BottomSheet).last).topCenter +
                const Offset(0, 10);
      await tester.flingFrom(from, const Offset(0, 600), 2000);
  }
  await settle(tester, seconds: 1);
  return true;
}

/// Expects the open choice sheet to be the question with [title], one red
/// row [row], and [sentence] below it.
void expectQuestion(
  WidgetTester tester, {
  required String title,
  required String row,
  required String sentence,
}) {
  expect(find.text(title), findsOneWidget, reason: 'no question "$title"');
  final first = find.byKey(AppChoiceSheet.choiceKey(0));
  expect(first, findsOneWidget);
  expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsNothing);
  final label = find.descendant(of: first, matching: find.text(row));
  expect(label, findsOneWidget, reason: 'no row "$row"');
  expect(
    find.descendant(of: first, matching: find.text(sentence)),
    findsOneWidget,
    reason: 'no sentence "$sentence"',
  );
  final color = tester.widget<Text>(label).style?.color;
  expect(color, Theme.of(tester.element(first)).colorScheme.error);
  for (final wrong in ['Abbrechen', 'OK', 'Ja']) {
    expect(find.text(wrong), findsNothing);
  }
  expect(find.byType(AlertDialog), findsNothing);
  expect(find.byType(Dialog), findsNothing);
}

/// A red JPEG for the photo-only case.
Uint8List aPhoto() => redJpeg();
