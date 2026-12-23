// Source: K125 to K128 of lib/features/shoppinglist/CRITERIA.md (issue #1068):
// the three sizes of the tray, typing in the compact tray, the tray standing
// still while a sheet opens, and the tray moving with the keyboard.
// Not tested (phone only): how a pull feels, how far "far" is (K125); that
// no jump is seen while a sheet slides (K127); the motion itself (K128).
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

enum _Size { compact, normal, large }

void main() {
  setUpAll(loadAppFonts);

  // Eight open entries (two rows of four), many tiles under "Zuletzt
  // verwendet", so that a large tray has more rows to show.
  List<Map<String, dynamic>> stored() => [
    for (var i = 1; i <= 8; i++)
      storedEntry('Artikel $i', addedAt: hoursBefore(100 - i)),
    for (var i = 1; i <= 24; i++)
      storedTicked(
        'Zutat ${i.toString().padLeft(2, '0')}',
        at: hoursBefore(60 - i),
      ),
  ];

  /// The size the tray shows now, against the height [normal] it had when the
  /// list was opened.
  _Size sizeOf(WidgetTester tester, double normal) {
    if (keyed('shopping_list_tray_tiles').evaluate().isEmpty) {
      return _Size.compact;
    }
    final height = trayHeight(tester);
    return height > normal + 20 ? _Size.large : _Size.normal;
  }

  Future<double> openList(WidgetTester tester) async {
    await pumpTrayPage(tester, stored: stored());
    return trayHeight(tester);
  }

  Future<void> pullQuickly(
    WidgetTester tester,
    Finder handle,
    double dy,
  ) async {
    await tester.fling(handle, Offset(0, dy), 1500);
    await settle(tester);
  }

  Finder handle() => keyed('shopping_list_tray_handle');

  group('K125: the tray has three sizes and a handle', () {
    testWidgets('K125: the list opens with the normal size: handle, input, '
        'the three words and the first rows of tiles', (tester) async {
      final normal = await openList(tester);

      expect(handle(), findsOneWidget);
      expect(keyed('shopping_list_tray_input'), findsOneWidget);
      expect(keyed('shopping_list_tray_recent'), findsOneWidget);
      expect(keyed('shopping_list_tray_favorites'), findsOneWidget);
      expect(keyed('shopping_list_tray_stock'), findsOneWidget);
      expect(trayNames(tester), isNotEmpty);
      expect(sizeOf(tester, normal), _Size.normal);
    });

    testWidgets('K125: compact shows the handle and the input with its '
        'button; no words, no tiles', (tester) async {
      await openList(tester);

      await pullQuickly(tester, handle(), 120);

      expect(handle(), findsOneWidget);
      expect(keyed('shopping_list_tray_input'), findsOneWidget);
      expect(keyed('shopping_list_import_button'), findsOneWidget);
      expect(keyed('shopping_list_tray_recent'), findsNothing);
      expect(keyed('shopping_list_tray_tiles'), findsNothing);
    });

    testWidgets('K125: large shows more rows than normal, and of the list '
        'above only its last row stays in sight', (tester) async {
      final normal = await openList(tester);
      final rowsBefore = trayNames(tester).length;

      await pullQuickly(tester, handle(), -120);

      expect(sizeOf(tester, normal), _Size.large);
      expect(keyed('shopping_list_tray_recent'), findsOneWidget);
      expect(trayNames(tester).length, greaterThan(rowsBefore));
      final listTop = tester.getTopLeft(keyed('shopping_list_home_list')).dy;
      final visible = [
        for (final name in homeNames(tester))
          if (tester.getRect(homeTile(name)).bottom <= trayTop(tester) + 1 &&
              tester.getRect(homeTile(name)).top >= listTop - 1)
            name,
      ];
      expect(
        {for (final name in visible) tester.getTopLeft(homeTile(name)).dy},
        hasLength(1),
        reason: 'one row of the list in sight',
      );
      expect(visible, containsAll(['Artikel 5', 'Artikel 8']));
    });

    final steps = <(String, _Size, Future<void> Function(WidgetTester), _Size)>[
      (
        'pull the handle down',
        _Size.normal,
        (tester) => pullQuickly(tester, handle(), 120),
        _Size.compact,
      ),
      (
        'pull the handle up',
        _Size.compact,
        (tester) => pullQuickly(tester, handle(), -120),
        _Size.normal,
      ),
      (
        'pull the handle up',
        _Size.normal,
        (tester) => pullQuickly(tester, handle(), -120),
        _Size.large,
      ),
      (
        'pull the handle down',
        _Size.large,
        (tester) => pullQuickly(tester, handle(), 120),
        _Size.normal,
      ),
      ('tap the handle', _Size.compact, tapHandle, _Size.normal),
      ('tap the handle', _Size.normal, tapHandle, _Size.large),
      ('tap the handle', _Size.large, tapHandle, _Size.normal),
      (
        'pull the tiles down from their first row',
        _Size.large,
        (tester) => pullQuickly(tester, keyed('shopping_list_tray_tiles'), 300),
        _Size.normal,
      ),
      (
        'pull the tiles down from their first row',
        _Size.normal,
        (tester) => pullQuickly(tester, keyed('shopping_list_tray_tiles'), 300),
        _Size.normal,
      ),
    ];
    for (final (what, from, act, to) in steps) {
      // The bouncing physics of iOS send no overscroll, so the pull from the
      // tiles must work there as well.
      testWidgets(
        'K125: $what: ${from.name} to ${to.name}',
        variant: what.startsWith('pull the tiles')
            ? const TargetPlatformVariant({
                TargetPlatform.android,
                TargetPlatform.iOS,
              })
            : const DefaultTestVariant(),
        (tester) async {
          final normal = await openList(tester);
          // Bring the tray to the size [from].
          if (from == _Size.compact) {
            await pullQuickly(tester, handle(), 120);
          } else if (from == _Size.large) {
            await pullQuickly(tester, handle(), -120);
          }
          expect(sizeOf(tester, normal), from, reason: 'the start size');

          await act(tester);

          expect(sizeOf(tester, normal), to);
        },
      );
    }

    testWidgets('K125: pulling to compact closes the keyboard', (tester) async {
      await openList(tester);
      await openTrayKeyboard(tester);
      expect(tester.testTextInput.isVisible, isTrue);

      await pullQuickly(tester, handle(), 120);

      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('K126: typing in the compact tray opens it for the hits', () {
    testWidgets('K126: a tap on the input and "Mil" opens the normal size '
        'with the hits; OK and closing the keyboard make it compact again', (
      tester,
    ) async {
      final normal = await openList(tester);
      await pullQuickly(tester, handle(), 120);
      expect(sizeOf(tester, normal), _Size.compact);

      await openTrayKeyboard(tester);
      await typeInTray(tester, 'Mil');

      expect(sizeOf(tester, normal), _Size.normal);
      expect(trayTile('Milch'), findsOneWidget);

      await pressOkInTray(tester);
      // The back button of the phone: the keyboard goes down step by step
      // and the input keeps its cursor.
      await setKeyboardInset(tester, 150);
      await setKeyboardInset(tester, 60);
      await setKeyboardInset(tester, 0);
      expect(trayInputHasFocus(tester), isTrue, reason: 'back keeps the focus');

      expect(sizeOf(tester, normal), _Size.compact);
    });

    testWidgets('K126: after the keyboard left by the back button (the '
        'input keeps its cursor) and the tray is compact, a new tap into the '
        'input opens the keyboard and typing shows the hits in the normal '
        'size', (tester) async {
      final normal = await openList(tester);
      await pullQuickly(tester, handle(), 120);
      await openTrayKeyboard(tester);
      await typeInTray(tester, 'Mil');
      await pressOkInTray(tester);
      await setKeyboardInset(tester, 150);
      await setKeyboardInset(tester, 60);
      await setKeyboardInset(tester, 0);
      expect(trayInputHasFocus(tester), isTrue, reason: 'back keeps the focus');
      expect(sizeOf(tester, normal), _Size.compact);

      // A new tap into the input, which still has the cursor.
      await tester.tap(keyed('shopping_list_tray_input'));
      await settle(tester);
      await setKeyboardInset(tester, 300);
      // OK took "Milch" onto the list; a number would be a quantity (K123).
      await typeInTray(tester, 'Butter');

      expect(sizeOf(tester, normal), _Size.normal);
      expect(trayTile('Butter'), findsOneWidget);
    });
  });

  group('K127: the tray stands still while a sheet opens or closes', () {
    Finder closeX() => closeIconIn(openSheet).first;

    Future<void> expectStill(
      WidgetTester tester,
      double top,
      Future<void> Function() open,
      Future<void> Function() close,
    ) async {
      final tops = <double>[top];
      await open();
      tops.addAll(await trayTopsOver(tester));
      await close();
      tops.addAll(await trayTopsOver(tester));
      await settle(tester);
      tops.add(trayTop(tester));
      expect(
        tops.where((value) => (value - top).abs() > 0.01),
        isEmpty,
        reason: 'the top edge of the tray never changes; it was: $tops',
      );
      expect(sheetIsOpen, isFalse);
      expect(trayInputHasFocus(tester), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    }

    testWidgets('K127: tap a tile of the list, close the sheet with ×', (
      tester,
    ) async {
      await openList(tester);
      final top = trayTop(tester);

      await expectStill(
        tester,
        top,
        () => tester.tap(homeTile('Artikel 1')),
        () async {
          await settle(tester);
          await tester.tap(closeX());
        },
      );
    });

    testWidgets('K127: tap a tile while the tray input has the keyboard '
        'open, then close the sheet', (tester) async {
      await openList(tester);
      await openTrayKeyboard(tester);
      final top = trayTop(tester);

      await expectStill(
        tester,
        top,
        () => tester.tap(homeTile('Artikel 1')),
        () async {
          await settle(tester);
          await tester.tap(closeX());
        },
      );
    });

    testWidgets('K127: tap a tile, type in the note field, close the sheet '
        'with the keyboard open', (tester) async {
      await openList(tester);
      final top = trayTop(tester);

      await expectStill(
        tester,
        top,
        () async {
          await tester.tap(homeTile('Artikel 1'));
          await settle(tester);
          await tester.showKeyboard(keyed('shopping_list_sheet_note_field'));
          await tester.enterText(
            keyed('shopping_list_sheet_note_field'),
            'die magere',
          );
          tester.view.viewInsets = const FakeViewPadding(bottom: 300);
          addTearDown(tester.view.resetViewInsets);
        },
        () async {
          await settle(tester);
          await tester.tap(closeX());
          await tester.pump(const Duration(milliseconds: 16));
          tester.testTextInput.hide();
          tester.view.viewInsets = FakeViewPadding.zero;
        },
      );
    });

    testWidgets('K127: press and hold a tray tile, then close its sheet', (
      tester,
    ) async {
      await openList(tester);
      final top = trayTop(tester);

      await expectStill(
        tester,
        top,
        () => tester.longPress(trayTile('Zutat 24')),
        () async {
          await settle(tester);
          await tester.tap(closeX());
        },
      );
    });
  });

  group('K128: the tray moves with the keyboard, without bouncing', () {
    testWidgets('K128: tapping the input: the tray rises with the keyboard, '
        'never moving down on the way; the input stays above the keyboard', (
      tester,
    ) async {
      await openList(tester);
      final height = tester.view.physicalSize.height;
      await tester.showKeyboard(keyed('shopping_list_tray_input'));

      final tops = await trayTopsWhileKeyboard(tester, [
        20,
        60,
        120,
        180,
        240,
        300,
      ]);

      for (var i = 1; i < tops.length; i++) {
        expect(
          tops[i],
          lessThanOrEqualTo(tops[i - 1] + 0.5),
          reason: 'frame $i moved down; tops: $tops',
        );
      }
      expect(tops.last, lessThan(tops.first), reason: 'the tray rose');
      final tray = tester.getRect(keyed('shopping_list_tray'));
      expect(tray.bottom, lessThanOrEqualTo(height - 300 + 0.5));
      expect(tray.top, greaterThanOrEqualTo(0));
      expect(
        tester.getRect(keyed('shopping_list_tray_input')).bottom,
        lessThanOrEqualTo(height - 300 + 0.5),
        reason: 'the input stays above the keyboard',
      );
    });

    testWidgets('K128: closing the keyboard: the tray goes down with it, '
        'never moving up on the way', (tester) async {
      await openList(tester);
      final start = trayTop(tester);
      await openTrayKeyboard(tester);
      await settle(tester);

      final tops = await trayTopsWhileKeyboard(tester, [
        240,
        180,
        120,
        60,
        20,
        0,
      ]);

      for (var i = 1; i < tops.length; i++) {
        expect(
          tops[i],
          greaterThanOrEqualTo(tops[i - 1] - 0.5),
          reason: 'frame $i moved up; tops: $tops',
        );
      }
      expect(tops.last, closeTo(start, 1), reason: 'back where it began');
    });

    testWidgets('K128: the tray never gets taller than the room above the '
        'keyboard', (tester) async {
      await openList(tester);
      await pullQuickly(tester, handle(), -120);
      final height = tester.view.physicalSize.height;
      await tester.showKeyboard(keyed('shopping_list_tray_input'));

      await trayTopsWhileKeyboard(tester, [300, 300, 300]);
      await settle(tester);

      final tray = tester.getRect(keyed('shopping_list_tray'));
      expect(tray.bottom, lessThanOrEqualTo(height - 300 + 0.5));
      expect(tray.top, greaterThanOrEqualTo(0));
    });
  });
}
