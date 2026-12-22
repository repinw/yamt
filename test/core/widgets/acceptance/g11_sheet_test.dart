// G11: the sheet "Icon ändern" itself: header, grid, frame, "Fertig", the ways
// out, and a failed save. The sheet is opened from the details sheet of the
// shopping list entry "Olivenöl" (it shows `oel`).
//
// Each test first shows what works today (the entry shows `oel`, its details
// sheet opens), then asks for the sheet. Red for the right reason: a tap on
// the picture opens no sheet "Icon ändern".
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

Future<IconWorld> _openSheet(
  WidgetTester tester, {
  bool smallPhoneBigText = false,
}) async {
  final world = await IconWorld.open(tester);
  await world.seed(tester, shopping: [shoppingEntry('Olivenöl', icon: 'oel')]);
  await world.start(tester);
  await tester.longPress(find.byKey(ShoppingListPageKeys.tile('Olivenöl')));
  await settle(tester);
  expect(find.byType(BottomSheet), findsOneWidget, reason: 'Details (K9).');
  expect(iconOnScreen('oel'), findsWidgets, reason: 'It shows `oel`.');
  expect(changePicture, findsOneWidget, reason: 'It is "Icon ändern".');
  await tester.tap(changePicture);
  await settle(tester);
  expect(find.text('Welches Icon passt?'), findsOneWidget);
  if (smallPhoneBigText) {
    // The same sheet on a small phone (360 x 640 dp) with the largest text
    // size.
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await settle(tester);
  }
  return world;
}

/// The scrolling grid inside the sheet.
Finder get _grid =>
    find.descendant(of: iconSheet, matching: find.byType(Scrollable)).first;

Finder get _close => find.descendant(
  of: iconSheet,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Icon &&
        (widget.icon == Icons.close || widget.icon == Icons.close_rounded),
  ),
);

/// The icon names of the delivered set, in the order of the file.
List<String> _delivered() {
  final json = jsonDecode(
    File('assets/item_icons/item_icons.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return (json['icons'] as Map<String, dynamic>).keys.toList();
}

void main() {
  testWidgets('G11: the header shows the current icon, the name and the '
      'question; "Fertig" and the X are there', (tester) async {
    await _openSheet(tester);

    expect(iconIn(iconSheet, 'oel'), findsWidgets);
    expect(
      find.descendant(of: iconSheet, matching: find.text('Olivenöl')),
      findsOneWidget,
    );
    expect(find.text('Welches Icon passt?'), findsOneWidget);
    expect(find.text('Fertig'), findsOneWidget);
    expect(_close, findsOneWidget);
    await drain(tester);
  });

  testWidgets('G11: with text size 2.0 on a phone of 360 x 640 dp the sheet '
      'does not overflow and "Fertig" can be tapped', (tester) async {
    await _openSheet(tester, smallPhoneBigText: true);

    expect(iconSheet, findsOneWidget);
    final done = find.descendant(of: iconSheet, matching: find.text('Fertig'));
    expect(done, findsOneWidget, reason: 'The sheet has "Fertig".');
    await tester.ensureVisible(done);
    await settle(tester);
    expect(
      tester.getRect(done).bottom,
      lessThanOrEqualTo(tester.view.physicalSize.height / 2),
      reason: '"Fertig" is on the screen.',
    );
    await tester.tap(done);
    await settle(tester);

    expect(iconSheet, findsNothing, reason: '"Fertig" closes the sheet.');
    await drain(tester);
  });

  testWidgets('G11: the grid holds every icon of the set in the delivered '
      'order, and the current icon is framed', (tester) async {
    await _openSheet(tester);
    final delivered = _delivered();

    // Walk down the grid and note each tile once, in the order it shows.
    final seen = <String>[];
    for (var round = 0; round < 60; round++) {
      final tiles =
          [
            for (final element in anyIconIn(iconSheet).evaluate())
              if (element.widget.key case final ValueKey<String> key)
                (
                  key.value.substring('item-icon-'.length),
                  tester.getTopLeft(find.byWidget(element.widget)),
                ),
          ]..sort((a, b) {
            final byRow = a.$2.dy.compareTo(b.$2.dy);
            return byRow != 0 ? byRow : a.$2.dx.compareTo(b.$2.dx);
          });
      for (final (name, _) in tiles) {
        if (!seen.contains(name)) seen.add(name);
      }
      if (seen.length >= delivered.length) break;
      await tester.drag(_grid, const Offset(0, -300));
      await settle(tester);
    }

    expect(seen.toSet(), delivered.toSet(), reason: 'All icons of the set.');
    // The order of the file, with the header's own icon left out of the way.
    final inGridOrder = seen.toList();
    expect(
      inGridOrder.where((n) => n != 'oel').toList(),
      delivered.where((n) => n != 'oel').toList(),
    );
    await tester.drag(_grid, const Offset(0, 100000));
    await settle(tester);
    expect(isFramed(tester, 'oel'), isTrue, reason: 'The current is framed.');
    await drain(tester);
  });

  testWidgets('G11: a tap alone moves the frame and saves nothing', (
    tester,
  ) async {
    final world = await _openSheet(tester);
    final writes = world.firestore.writeOps;

    await choose(tester, 'tomate', done: false);

    expect(isFramed(tester, 'tomate'), isTrue);
    expect(isFramed(tester, 'oel'), isFalse);
    expect(world.firestore.writeOps, writes, reason: 'Nothing is saved yet.');
    await drain(tester);
  });

  testWidgets('G11: "Fertig" after a tap closes the sheet and "Olivenöl" '
      'shows `tomate`', (tester) async {
    await _openSheet(tester);

    await choose(tester, 'tomate');

    expect(find.text('Welches Icon passt?'), findsNothing);
    expect(iconOnScreen('tomate'), findsWidgets);
    expect(iconOnScreen('oel'), findsNothing);
    await drain(tester);
  });

  for (final way in ['the X', 'a tap beside the sheet', 'back']) {
    testWidgets('G11: $way closes the sheet and "Olivenöl" still shows '
        '`oel`', (tester) async {
      final world = await _openSheet(tester);
      final writes = world.firestore.writeOps;
      await choose(tester, 'tomate', done: false);

      switch (way) {
        case 'the X':
          await tester.tap(_close);
        case 'back':
          await tester.binding.handlePopRoute();
        default:
          await tester.tapAt(const Offset(5, 5));
      }
      await settle(tester);

      expect(find.text('Welches Icon passt?'), findsNothing);
      expect(iconOnScreen('oel'), findsWidgets);
      expect(iconOnScreen('tomate'), findsNothing);
      expect(world.firestore.writeOps, writes);
      await drain(tester);
    });
  }

  testWidgets('G11: "Fertig" without a change closes the sheet and '
      'changes nothing', (tester) async {
    final world = await _openSheet(tester);
    final writes = world.firestore.writeOps;

    await tester.tap(find.text('Fertig'));
    await settle(tester);

    expect(find.text('Welches Icon passt?'), findsNothing);
    expect(iconOnScreen('oel'), findsWidgets);
    expect(world.firestore.writeOps, writes);
    await drain(tester);
  });

  for (final fails in [false, true]) {
    testWidgets('G11: another route covers the sheet while "Fertig" saves; '
        'afterwards ${fails ? 'the error line shows' : 'the sheet closes'} '
        'and there is no spinner left', (tester) async {
      final world = await _openSheet(tester);
      await choose(tester, 'tomate', done: false);
      final before = textsInSheet(tester);
      final hang = Completer<void>();
      world.firestore.hangNextWrite = hang;

      await tester.tap(find.text('Fertig'));
      await tester.pump();
      final context = world.navigatorKey.currentContext;
      expect(context, isNotNull, reason: 'The phone has a navigator.');
      showDialog<void>(
        context: context!,
        builder: (_) => const AlertDialog(content: Text('Dialog')),
      );
      await settle(tester);
      expect(find.text('Dialog'), findsOneWidget, reason: 'It covers.');

      world.firestore.offline = fails;
      hang.complete();
      await settle(tester);
      Navigator.of(context).pop();
      await settle(tester);

      expect(find.text('Dialog'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
        reason: 'Nothing keeps spinning.',
      );
      if (fails) {
        expect(iconSheet, findsOneWidget, reason: 'The sheet stays open.');
        expect(isFramed(tester, 'tomate'), isTrue);
        expect(
          textsInSheet(tester).length,
          greaterThan(before.length),
          reason: 'An error line shows inside the sheet.',
        );
        await tester.tap(_close);
        await settle(tester);
      } else {
        expect(iconSheet, findsNothing, reason: 'The sheet closed.');
      }
      await drain(tester);
    });
  }

  testWidgets('G11: a failed save shows an error line inside the sheet, '
      'keeps `tomate` framed, changes nothing and queues nothing', (
    tester,
  ) async {
    final world = await _openSheet(tester);
    await choose(tester, 'tomate', done: false);
    final before = textsInSheet(tester);
    world.firestore.offline = true;
    world.firestore.resetCounts();

    await tester.tap(find.text('Fertig'));
    await settle(tester);

    expect(find.text('Welches Icon passt?'), findsOneWidget, reason: 'Open.');
    expect(isFramed(tester, 'tomate'), isTrue);
    expect(
      textsInSheet(tester).length,
      greaterThan(before.length),
      reason: 'An error line shows inside the sheet.',
    );
    expect(world.firestore.queuedWrites, 0, reason: 'Nothing is queued.');
    await tester.tap(_close);
    await settle(tester);
    expect(iconOnScreen('oel'), findsWidgets);
    expect(iconOnScreen('tomate'), findsNothing);
    world.firestore.offline = false;
    await drain(tester);
  });
}
