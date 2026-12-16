import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_selection.dart';

import '../../../acceptance/acceptance_contract.dart';

DiaryTilePlacement _placement(String id, List<String> stack) =>
    DiaryTilePlacement(
      id: id,
      size: DiaryTileSize.s4x1,
      mode: DiaryTileModes.numbers,
      stack: stack,
    );

DiaryDashboardSelection _selection(VoidCallback onChanged) =>
    DiaryDashboardSelection(rectOf: (_) => null, onChanged: onChanged);

void main() {
  late int changes;
  late DiaryDashboardSelection selection;

  setUp(() {
    changes = 0;
    selection = _selection(() => changes += 1);
    addTearDown(selection.dispose);
  });

  test('D12: the "x" key of the app is the key the acceptance tests use', () {
    expect(DiaryTileEditKeys.menuClose, TileEditKeys.menuClose);
    expect(DiaryTileEditKeys.menuClose.value, 'diary-tile-menu-close');
  });

  group('D32: cover', () {
    test('nothing covers the dashboard at first', () {
      expect(selection.covered, isFalse);
    });

    test('a view or sheet covers it until it ends, and the page is told '
        'at both ends', () async {
      final sheet = Completer<void>();

      selection.cover(sheet.future);

      expect(selection.covered, isTrue);
      expect(changes, 1);

      sheet.complete();
      await pumpEventQueue();

      expect(selection.covered, isFalse);
      expect(changes, 2);
    });

    test('two open at once cover it until the last one ends', () async {
      final first = Completer<void>();
      final second = Completer<void>();
      selection
        ..cover(first.future)
        ..cover(second.future);

      first.complete();
      await pumpEventQueue();
      expect(selection.covered, isTrue);

      second.complete();
      await pumpEventQueue();
      expect(selection.covered, isFalse);
    });

    test(
      'a sheet that ends after the dashboard is gone tells nobody',
      () async {
        var told = 0;
        final other = _selection(() => told += 1);
        final sheet = Completer<void>();
        other.cover(sheet.future);
        final before = told;

        other.dispose();
        sheet.complete();
        await pumpEventQueue();

        expect(told, before);
      },
    );
  });

  group('D19: hidden', () {
    test('the tile that takes the place of a hidden bottom tile stays '
        'selected and the stack shows its bottom tile again', () {
      selection
        ..tap(DiaryTileIds.steps)
        ..setFront(DiaryTileIds.steps, DiaryTileIds.week);
      final stack = _placement(DiaryTileIds.steps, [DiaryTileIds.week]);
      expect(selection.frontOf(stack), DiaryTileIds.week, reason: 'setup');

      selection.hidden(DiaryTileIds.week);

      expect(selection.id, DiaryTileIds.week);
      expect(selection.frontOf(stack), DiaryTileIds.steps);
    });

    test('with no tile to take its place the selection stays', () {
      selection
        ..tap(DiaryTileIds.weight)
        ..hidden(null);

      expect(selection.id, DiaryTileIds.weight);
    });
  });

  group('D12: menu', () {
    test('a tap on a fresh tile opens its menu, a tap on it again closes '
        'it, one more opens it', () {
      expect(selection.tap(DiaryTileIds.steps), isTrue);
      expect(selection.menuOpen, isTrue);

      expect(selection.tap(DiaryTileIds.steps), isFalse);
      expect(selection.menuOpen, isFalse);

      selection.tap(DiaryTileIds.steps);
      expect(selection.menuOpen, isTrue);
    });

    test('closeMenu keeps the tile selected', () {
      selection
        ..tap(DiaryTileIds.steps)
        ..closeMenu();

      expect(selection.menuOpen, isFalse);
      expect(selection.id, DiaryTileIds.steps);
    });
  });
}
