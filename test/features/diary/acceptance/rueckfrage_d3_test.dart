// Acceptance tests of D3 (Rückfrage vor Datenverlust): the tiles
// "Zurücksetzen" asks first when an own layout is saved.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';

import 'acceptance_harness.dart';
import 'rueckfrage_harness_b.dart';

void main() {
  final now = DateTime(2026, 6, 17, 12);
  final addedTile = find.byKey(DiaryDashboardKeys.tile(DiaryTileIds.kcal));

  /// The diary in edit mode; with [ownLayout] the kcal tile is added (the
  /// steps tile of the criterion is any added tile).
  Future<DiaryAcceptanceHarness> editTiles(
    WidgetTester tester, {
    required bool ownLayout,
  }) async {
    final harness = DiaryAcceptanceHarness(now: now);
    // A weight of the day keeps the "weight missing" prompt (with its own
    // "OK") off the page, so the question's buttons are the only ones.
    harness.weights.entries.add(
      ManualHealthWeightEntry(day: DateTime(2026, 6, 17), weightKg: 80),
    );
    await harness.pumpDiary(tester);
    if (ownLayout) {
      await tester.runAsync(
        () => harness.container
            .read(diaryDashboardLayoutControllerProvider.notifier)
            .show(DiaryTileIds.kcal),
      );
    }
    harness.container
        .read(diaryDashboardEditControllerProvider.notifier)
        .start();
    await settle(tester);
    return harness;
  }

  Future<void> tapReset(WidgetTester tester) async {
    await tester.tap(find.byKey(DiaryDashboardKeys.reset));
    await settleSheet(tester);
  }

  testWidgets('D3: reset with an own layout asks with the choice sheet', (
    tester,
  ) async {
    await editTiles(tester, ownLayout: true);
    expect(addedTile, findsOneWidget);

    await tapReset(tester);

    expectChoiceSheet(
      title: 'Kachel-Anordnung zurücksetzen?',
      row: 'Zurücksetzen',
      sentence:
          'Wir löschen deine Anordnung und zeigen die Kacheln wie am Anfang.',
    );
    // Must not: the layout is gone before the row is tapped.
    expect(addedTile, findsOneWidget);
  });

  testWidgets('D3: tapping the row "Zurücksetzen" shows the tiles as at the '
      'start', (tester) async {
    await editTiles(tester, ownLayout: true);
    await tapReset(tester);
    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsOneWidget);

    await tapChoiceRow(tester);

    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsNothing);
    expect(addedTile, findsNothing);
    expect(
      find.byKey(DiaryDashboardKeys.tile(DiaryTileIds.budget)),
      findsOneWidget,
    );
  });

  for (final way in SheetWayOut.values) {
    testWidgets('D3: leaving the question by ${way.label} keeps my layout and '
        'edit mode', (tester) async {
      await editTiles(tester, ownLayout: true);
      await tapReset(tester);
      expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsOneWidget);

      await leaveSheet(tester, way);

      expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsNothing);
      expect(addedTile, findsOneWidget);
      expect(find.byKey(DiaryDashboardKeys.done), findsOneWidget);
    });
  }

  testWidgets('D3: without an own layout "Zurücksetzen" acts without a '
      'question', (tester) async {
    await editTiles(tester, ownLayout: false);

    await tapReset(tester);

    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsNothing);
    expect(find.byKey(DiaryDashboardKeys.done), findsOneWidget);
    expect(addedTile, findsNothing);
  });
}
