// D18 of lib/features/diary/CRITERIA.md (#1061), sharpened 2026-12-19: the big
// "Kachel hinzufügen" also stands when the layout holds tiles but none is
// drawn outside edit mode (tiles with nothing to show).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

void main() {
  group('D18', () {
    testWidgets('D18: only the week tile in mode "Aus": the big "Kachel '
        'hinzufügen" stands and a tap starts edit mode', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.week)],
        hidden: [DiaryTileIds.budget, DiaryTileIds.steps, DiaryTileIds.entries],
      );
      await harness.pumpDiary(tester);
      await chooseModeInDiary(tester, WeekBalanceMode.off);

      expect(inEditMode(), isFalse);
      final big = find.byKey(TileEditKeys.emptyAdd);
      expect(big, findsOneWidget);

      await tester.tap(big);
      await settle(tester);

      expect(inEditMode(), isTrue);
    });

    testWidgets('D18: only the steps tile on a coming day: the big "Kachel '
        'hinzufügen" stands and a tap starts edit mode', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.steps)],
        hidden: [DiaryTileIds.budget, DiaryTileIds.week, DiaryTileIds.entries],
      );
      await harness.pumpDiary(tester);
      await nextDay(tester);

      expect(inEditMode(), isFalse);
      final big = find.byKey(TileEditKeys.emptyAdd);
      expect(big, findsOneWidget);

      await tester.tap(big);
      await settle(tester);

      expect(inEditMode(), isTrue);
    });

    testWidgets('D18: only the week tile in mode "Nur anzeigen": the tile is '
        'drawn and the big symbol is not shown', (tester) async {
      final harness = dashboardDay();
      await saveLayout(harness, tiles: [place(DiaryTileIds.week)]);
      await harness.pumpDiary(tester);

      expect(tileSlot(DiaryTileIds.week), findsOneWidget);
      expect(find.byKey(TileEditKeys.emptyAdd), findsNothing);
    });
  });
}
