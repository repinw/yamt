// The look of the dashboard's edit mode (#1061, D10 to D12, D31, D32, D34,
// D35 of lib/features/diary/CRITERIA.md): the menu after a view or sheet
// closed, where the outline stands, how the dimming darkens tiles without a
// card, and how the three macro values spread. The acceptance tests in
// test/features/diary/acceptance hold the criteria; these hold the build's
// own choices that the criteria leave to the builder.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_dim.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tile_number.dart';

import '../../../acceptance/acceptance_harness.dart';
import '../../../acceptance/tile_edit_harness.dart';
import '../../../acceptance/tile_edit_pixels.dart';

/// Saves [tiles] with the tiles in [bare] standing without background.
Future<void> _saveLayout(
  DiaryAcceptanceHarness harness, {
  required List<DiaryTilePlacement> tiles,
  List<String> bare = const [],
  List<String> hidden = const [],
}) async {
  final layout = DiaryDashboardLayout(
    tiles: tiles,
    hidden: hidden,
    noBackground: bare,
  );
  await harness.preferences.setString(
    savedLayoutKey,
    jsonEncode(layout.toJson()),
  );
}

Rect _outline(WidgetTester tester, String id) => tester.getRect(
  find
      .descendant(of: tileSlot(id), matching: find.byKey(TileEditKeys.outline))
      .first,
);

void _expectOutlineOutside(WidgetTester tester, String id) {
  final slot = slotRect(tester, id);
  final outline = _outline(tester, id);
  expect(outline.left, lessThan(slot.left), reason: '$id: left');
  expect(outline.top, lessThan(slot.top), reason: '$id: top');
  expect(outline.right, greaterThan(slot.right), reason: '$id: right');
  expect(outline.bottom, greaterThan(slot.bottom), reason: '$id: bottom');
}

void _expectOutlineOnBox(WidgetTester tester, String id) {
  final slot = slotRect(tester, id);
  final outline = _outline(tester, id);
  expect(outline.left, closeTo(slot.left, 0.5), reason: '$id: left');
  expect(outline.top, closeTo(slot.top, 0.5), reason: '$id: top');
  expect(outline.right, closeTo(slot.right, 0.5), reason: '$id: right');
  expect(outline.bottom, closeTo(slot.bottom, 0.5), reason: '$id: bottom');
}

Future<void> _pumpEditMode(
  WidgetTester tester, {
  required List<DiaryTilePlacement> tiles,
  required String hold,
  List<String> bare = const [],
}) async {
  final harness = dashboardDay();
  await _saveLayout(harness, tiles: tiles, bare: bare);
  await harness.pumpDiary(tester);
  await holdTile(tester, hold);
  expect(inEditMode(), isTrue, reason: 'the setup: edit mode');
}

void main() {
  group('D32: the menu after a view or sheet closed', () {
    Future<void> openMenu(WidgetTester tester) => _pumpEditMode(
      tester,
      tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
      hold: DiaryTileIds.weight,
    );

    testWidgets('after a settings sheet closes, the menu stands in its '
        'place again, drawn and taking taps', (tester) async {
      await openMenu(tester);
      final rect = menuRect(tester);

      await tapMenuAction(tester, TileMenuAction.settings);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      expect(openSheet, findsNothing);
      expect(menuTitled(tester, 'Gewicht'), isTrue);
      expect(menuRect(tester), rect, reason: 'same place');
      await tester.tap(find.byKey(TileEditKeys.menuClose));
      await settle(tester);
      expect(menuOpen(tester), isFalse, reason: 'it takes taps again');
    });

    testWidgets('after a stack sheet closes, the menu is back', (tester) async {
      await openMenu(tester);

      await tapMenuAction(tester, TileMenuAction.createStack);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      expect(find.byKey(TileEditKeys.stackSheet), findsNothing);
      expect(menuTitled(tester, 'Gewicht'), isTrue);
    });

    testWidgets('after the view closes with "Fertig", the menu is back', (
      tester,
    ) async {
      await openMenu(tester);
      final rect = menuRect(tester);

      await tapMenuAction(tester, TileMenuAction.view);
      await tester.tap(
        find.descendant(
          of: find.byKey(TileEditKeys.viewSheet),
          matching: find.text('Fertig'),
        ),
      );
      await settle(tester);

      expect(find.byKey(TileEditKeys.viewSheet), findsNothing);
      expect(menuTitled(tester, 'Gewicht'), isTrue);
      expect(menuRect(tester), rect, reason: 'same place');
    });
  });

  group('D34: where the outline stands', () {
    testWidgets('a tile with its background has the outline on its box', (
      tester,
    ) async {
      await _pumpEditMode(
        tester,
        tiles: [place(DiaryTileIds.week), place(DiaryTileIds.weight)],
        hold: DiaryTileIds.weight,
      );

      _expectOutlineOnBox(tester, DiaryTileIds.week);
      _expectOutlineOnBox(tester, DiaryTileIds.weight);
    });

    testWidgets('Essensliste has its outline outside its box', (tester) async {
      await _pumpEditMode(
        tester,
        tiles: [place(DiaryTileIds.entries), place(DiaryTileIds.weight)],
        hold: DiaryTileIds.weight,
      );

      _expectOutlineOutside(tester, DiaryTileIds.entries);
    });

    testWidgets('a tile without background has its outline outside its box, '
        'one with it still on its box', (tester) async {
      await _pumpEditMode(
        tester,
        tiles: [place(DiaryTileIds.week), place(DiaryTileIds.weight)],
        bare: const [DiaryTileIds.week],
        hold: DiaryTileIds.weight,
      );

      _expectOutlineOutside(tester, DiaryTileIds.week);
      _expectOutlineOnBox(tester, DiaryTileIds.weight);
    });

    testWidgets('the frame of the selected tile stays outside the outline', (
      tester,
    ) async {
      await _pumpEditMode(
        tester,
        tiles: [place(DiaryTileIds.week), place(DiaryTileIds.weight)],
        bare: const [DiaryTileIds.weight],
        hold: DiaryTileIds.weight,
      );

      final frame = tester.getRect(frameIn(DiaryTileIds.weight));
      final outline = _outline(tester, DiaryTileIds.weight);
      expect(frame.left, lessThan(outline.left));
      expect(frame.top, lessThan(outline.top));
      expect(frame.right, greaterThan(outline.right));
      expect(frame.bottom, greaterThan(outline.bottom));
    });
  });

  group('D11: the dimming', () {
    testWidgets("the dim layer is the theme's scrim colour", (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorScheme: const ColorScheme.light()),
          home: const SizedBox(
            width: 50,
            height: 50,
            child: DiaryDashboardDim(),
          ),
        ),
      );

      final box = tester.widget<DecoratedBox>(find.byKey(TileEditKeys.dim));
      final color = (box.decoration as BoxDecoration).color!;
      const scrim = Color(0xFF000000);
      expect(color.withValues(alpha: 1), scrim);
      expect(color.a, greaterThan(AppDashboard.dimOpacity - 0.001));
    });

    testWidgets('it darkens Essensliste, which has no card, and a tile '
        'without background, by more than 35 %', (tester) async {
      await _pumpEditMode(
        tester,
        tiles: [
          place(DiaryTileIds.weight),
          place(DiaryTileIds.budget),
          place(DiaryTileIds.entries),
          place(DiaryTileIds.week),
        ],
        bare: const [DiaryTileIds.week],
        hold: DiaryTileIds.weight,
      );
      final entries = slotRect(tester, DiaryTileIds.entries);
      final week = slotRect(tester, DiaryTileIds.week);
      final menu = menuRect(tester).inflate(2);
      expect(
        menu.overlaps(entries) || menu.overlaps(week),
        isFalse,
        reason: 'setup',
      );
      final open = await takeScreenShot(tester);

      await tester.tapAt(
        Offset(
          dashboardRect(tester).right - 6,
          slotRect(tester, DiaryTileIds.weight).center.dy,
        ),
      );
      await settle(tester);
      expect(menuOpen(tester), isFalse, reason: 'setup: closed');
      final closed = await takeScreenShot(tester);

      for (final (name, rect) in [('Essensliste', entries), ('Woche', week)]) {
        expect(
          open.meanLuminance(rect) / closed.meanLuminance(rect),
          lessThanOrEqualTo(0.65),
          reason: '$name is not clearly darker with the menu open',
        );
      }
    });
  });

  group('D35: macros "Zahlen" spread over the width', () {
    /// The three numbers of the macros tile at [size], left to right: the
    /// widget and its box on the screen, and the tile's slot.
    Future<(List<(DiaryTileNumber, Rect)>, Rect)> numbers(
      WidgetTester tester,
      DiaryTileSize size,
    ) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.macros, size: size, mode: DiaryTileModes.numbers),
        ],
        hidden: const [
          DiaryTileIds.budget,
          DiaryTileIds.week,
          DiaryTileIds.steps,
          DiaryTileIds.kcal,
          DiaryTileIds.weight,
          DiaryTileIds.entries,
        ],
      );
      await harness.pumpDiary(tester);
      await setGridWidth(tester, 412);
      final found = [
        for (final element
            in find
                .descendant(
                  of: tileSlot(DiaryTileIds.macros),
                  matching: find.byType(DiaryTileNumber),
                )
                .evaluate())
          (
            element.widget as DiaryTileNumber,
            tester.getRect(find.byWidget(element.widget)),
          ),
      ]..sort((a, b) => a.$2.left.compareTo(b.$2.left));
      return (found, slotRect(tester, DiaryTileIds.macros));
    }

    testWidgets('4x1: the first value at the left, the second in the '
        'middle, the third at the right', (tester) async {
      final (values, slot) = await numbers(tester, DiaryTileSize.s4x1);

      expect(values, hasLength(3));
      expect(
        [for (final (number, _) in values) number.alignment],
        [
          AlignmentDirectional.bottomStart,
          AlignmentDirectional.bottomCenter,
          AlignmentDirectional.bottomEnd,
        ],
      );
      expect(
        values.first.$2.left,
        closeTo(slot.left + AppDashboard.tilePadding, 1.5),
      );
      expect(values[1].$2.center.dx, closeTo(slot.center.dx, 2));
      expect(
        values.last.$2.right,
        closeTo(slot.right - AppDashboard.tilePadding, 1.5),
      );
    });

    testWidgets('4x2: the values keep their alignment at the start of '
        'their columns', (tester) async {
      final (values, slot) = await numbers(tester, DiaryTileSize.s4x2);

      expect(values, hasLength(3));
      expect(
        [for (final (number, _) in values) number.alignment],
        [
          AlignmentDirectional.bottomStart,
          AlignmentDirectional.bottomStart,
          AlignmentDirectional.bottomStart,
        ],
      );
      expect(
        values.first.$2.left,
        closeTo(slot.left + AppDashboard.tilePadding, 1.5),
      );
    });
  });
}
