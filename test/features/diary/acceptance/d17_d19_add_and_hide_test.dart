// D17, D18, D19 of lib/features/diary/CRITERIA.md (#1061): the "+" tile, the
// big "Kachel hinzufügen" on an empty dashboard, "Ausblenden".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show AlertDialog, Icons;
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

Finder get _addSheet => find.byKey(TileEditKeys.addSheet);

Future<void> _tapPlus(WidgetTester tester) async {
  final plus = find.byKey(TileEditKeys.plusTile);
  expect(plus, findsOneWidget);
  await tester.ensureVisible(plus);
  await settle(tester);
  await tester.tap(plus);
  await settle(tester);
}

Future<void> _hideTile(WidgetTester tester, String id) async {
  if (!inEditMode()) {
    await holdTile(tester, id);
  } else {
    await tapTile(tester, id);
    if (!menuOpen(tester)) {
      await tapTile(tester, id);
    }
  }
  await tapMenuAction(tester, TileMenuAction.hide);
}

void main() {
  group('D17', () {
    testWidgets('D17: the "+" tile stands after the last tile in edit mode '
        'and not outside it', (tester) async {
      await dashboardDay().pumpDiary(tester);
      expect(find.byKey(TileEditKeys.plusTile), findsNothing);

      await holdTile(tester, DiaryTileIds.steps);

      final plus = find.byKey(TileEditKeys.plusTile);
      expect(plus, findsOneWidget);
      expect(
        tester.getRect(plus).top,
        greaterThanOrEqualTo(slotRect(tester, DiaryTileIds.entries).bottom - 1),
      );
      expect(
        find.descendant(of: plus, matching: find.byIcon(Icons.add_rounded)),
        findsOneWidget,
        reason: 'a "+" in the middle',
      );

      await leaveEditMode(tester);
      expect(find.byKey(TileEditKeys.plusTile), findsNothing);
    });

    testWidgets('D17: the "+" tile stands there also when no tile is '
        'hidden', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [for (final spec in diaryDashboardTileSpecs) place(spec.id)],
      );
      await harness.pumpDiary(tester);

      await holdTile(tester, DiaryTileIds.budget);

      expect(find.byKey(TileEditKeys.plusTile), findsOneWidget);
    });

    testWidgets('D17: the sheet "Kachel hinzufügen" lists the hidden tiles '
        'under "Zusatzkacheln" and shows no empty heading', (tester) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.steps);

      await _tapPlus(tester);

      expect(_addSheet, findsOneWidget);
      expect(
        find.descendant(
          of: _addSheet,
          matching: find.text('Kachel hinzufügen'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _addSheet, matching: find.text('Zusatzkacheln')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _addSheet, matching: find.text('Hauptkacheln')),
        findsNothing,
        reason: 'no main tile is hidden',
      );
      for (final id in [
        DiaryTileIds.weight,
        DiaryTileIds.kcal,
        DiaryTileIds.macros,
        DiaryTileIds.tdee,
        DiaryTileIds.dayType,
        DiaryTileIds.meals,
        DiaryTileIds.overdue,
      ]) {
        expect(
          find.descendant(of: _addSheet, matching: find.text(tileNames[id]!)),
          findsOneWidget,
          reason: '${tileNames[id]} is listed',
        );
      }
    });

    testWidgets('D17: a hidden main tile is listed under "Hauptkacheln"', (
      tester,
    ) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.entries);
      await tapMenuAction(tester, TileMenuAction.hide);

      await _tapPlus(tester);

      expect(
        find.descendant(of: _addSheet, matching: find.text('Hauptkacheln')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _addSheet, matching: find.text('Essensliste')),
        findsOneWidget,
      );
      final heading = tester.getRect(
        find.descendant(of: _addSheet, matching: find.text('Hauptkacheln')),
      );
      final extras = tester.getRect(
        find.descendant(of: _addSheet, matching: find.text('Zusatzkacheln')),
      );
      expect(heading.top, lessThan(extras.top));
    });

    testWidgets('D17: picking "Gewicht" puts it at the end where the "+" '
        'tile was, at its default size, and the "+" tile after it, in view', (
      tester,
    ) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.steps);
      final plusTop = tester.getRect(find.byKey(TileEditKeys.plusTile)).top;
      await _tapPlus(tester);

      await tester.tap(
        find.descendant(of: _addSheet, matching: find.text('Gewicht')),
      );
      await settle(tester);

      expect(_addSheet, findsNothing);
      final weight = slotRect(tester, DiaryTileIds.weight);
      final entries = slotRect(tester, DiaryTileIds.entries);
      expect(weight.top, greaterThanOrEqualTo(entries.bottom - 1));
      expect(weight.width, closeTo(entries.width / 2, 8), reason: '2×1');
      final plus = tester.getRect(find.byKey(TileEditKeys.plusTile));
      expect(plus.top, greaterThanOrEqualTo(weight.bottom - 1));
      expect(plus.top, greaterThan(plusTop - 1));
      final screen =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(plus.bottom, lessThanOrEqualTo(screen), reason: 'in view');
    });
  });

  group('D18', () {
    Future<DiaryAcceptanceHarness> hideAll(WidgetTester tester) async {
      final harness = dashboardDay();
      await harness.pumpDiary(tester);
      for (final id in [
        DiaryTileIds.entries,
        DiaryTileIds.steps,
        DiaryTileIds.week,
        DiaryTileIds.budget,
      ]) {
        await _hideTile(tester, id);
      }
      return harness;
    }

    testWidgets('D18: without any tile a big "Kachel hinzufügen" stands in '
        'the middle; a tap starts edit mode and opens the sheet', (
      tester,
    ) async {
      await hideAll(tester);
      await leaveEditMode(tester);

      final big = find.byKey(TileEditKeys.emptyAdd);
      expect(big, findsOneWidget);
      expect(
        find.descendant(of: big, matching: find.text('Kachel hinzufügen')),
        findsOneWidget,
      );
      final dash = dashboardRect(tester);
      final rect = tester.getRect(big);
      expect(rect.center.dx, closeTo(dash.center.dx, 12));
      expect(shownSlotIds(tester), isEmpty);

      await tester.tap(big);
      await settle(tester);

      expect(inEditMode(), isTrue);
      expect(_addSheet, findsOneWidget);
    });

    testWidgets('D18: in edit mode the big symbol is not shown, the "+" '
        'tile stands there instead', (tester) async {
      await hideAll(tester);

      expect(inEditMode(), isTrue);
      expect(find.byKey(TileEditKeys.emptyAdd), findsNothing);
      expect(find.byKey(TileEditKeys.plusTile), findsOneWidget);
    });
  });

  group('D19', () {
    testWidgets('D19: "Ausblenden" takes Gewicht away at once without a '
        'question, the tiles after it move up, and it is listed in the '
        'sheet', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.weight),
          place(DiaryTileIds.entries),
        ],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      await tapTile(tester, DiaryTileIds.entries);
      await tapTile(tester, DiaryTileIds.entries);
      final entriesBefore = slotRect(tester, DiaryTileIds.entries).top;
      await tapTile(tester, DiaryTileIds.weight);
      if (!menuOpen(tester)) {
        await tapTile(tester, DiaryTileIds.weight);
      }

      await tapMenuAction(tester, TileMenuAction.hide);

      expect(tileSlot(DiaryTileIds.weight), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Rückgängig'), findsNothing);
      expect(
        slotRect(tester, DiaryTileIds.entries).top,
        lessThan(entriesBefore),
        reason: 'the tile after it moves up',
      );
      await _tapPlus(tester);
      expect(
        find.descendant(of: _addSheet, matching: find.text('Gewicht')),
        findsOneWidget,
      );
    });

    testWidgets('D19: hiding "Wochenbudget" does not change the mode '
        '"Nur anzeigen"', (tester) async {
      final harness = dashboardDay();
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.week);
      await tapMenuAction(tester, TileMenuAction.hide);
      await leaveEditMode(tester);

      await harness.push(tester, const SettingsPage());

      final tile = find.byKey(WeekCardKeys.settingsTile);
      await tester.ensureVisible(tile);
      await settle(tester);
      expect(
        find.descendant(of: tile, matching: find.text('Nur anzeigen')),
        findsOneWidget,
      );
    });
  });
}
