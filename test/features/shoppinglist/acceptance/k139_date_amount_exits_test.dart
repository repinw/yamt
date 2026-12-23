// Source: K139 of lib/features/shoppinglist/CRITERIA.md: the date, the amount,
// the ways out, the failed save, where the window opens, and large text.
// Today is Wednesday, 23 December 2026. Not tested (phone only): the real
// keyboard and date picker. Not tested: the picture or stand-in of "Butter"
// (no way to find it without a key).
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'regular_purchase_harness.dart';
import 'tray_harness.dart';

const _field = 'shopping_list_sheet_note_field';

Map<String, dynamic> _milk({int days = 7, int qty = 2}) => storedEntry(
  'Milch',
  repeatEveryDays: days,
  repeatQuantity: qty,
  nextDueDate: DateTime(2027, 1, 2),
);

void main() {
  setUpAll(loadAppFonts);

  group('K139: the date', () {
    testWidgets('K139: a date I picked stays when I tap "Alle 4 Wochen"', (
      tester,
    ) async {
      final app = await openRegularWindow(tester, [storedEntry('Butter')]);

      await tapDate(tester);
      await pickDayNextMonth(tester, '15');
      expect(dateShown(tester), 'Fr, 15. Jan.');
      await tapPick(tester, 'Alle 4 Wochen');

      expect(dateShown(tester), 'Fr, 15. Jan.');
      final item = await saveAndRead(tester, app);
      expect(sameDay(item.nextDueDate, DateTime(2027, 1, 15)), isTrue);
    });

    testWidgets('K139: a stored date stays when I tap "Alle 4 Wochen"', (
      tester,
    ) async {
      await openRegularWindow(tester, [_milk()], name: 'Milch');

      await tapPick(tester, 'Alle 4 Wochen');

      expect(dateShown(tester), 'Sa, 2. Jan.');
    });

    testWidgets('K139: a stored date: I pick 10 January', (tester) async {
      final app = await openRegularWindow(tester, [_milk()], name: 'Milch');

      await tapDate(tester);
      await pickDay(tester, '10');

      expect(dateShown(tester), 'So, 10. Jan.');
      final item = await saveAndRead(tester, app, name: 'Milch');
      expect(sameDay(item.nextDueDate, DateTime(2027, 1, 10)), isTrue);
    });

    testWidgets('K139: closing the date picker without a date changes '
        'nothing', (tester) async {
      await openRegularWindow(tester, [storedEntry('Butter')]);

      await tapDate(tester);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);

      expect(dateShown(tester), 'Mi, 30. Dez.');
      expect(regularWindow, findsOneWidget);
    });

    testWidgets('K139: the date picker offers days from today up to five '
        'years ahead', (tester) async {
      await openRegularWindow(tester, [storedEntry('Butter')]);

      await tapDate(tester);

      final picker = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(sameDay(picker.firstDate, DateTime(2026, 12, 23)), isTrue);
      expect(sameDay(picker.lastDate, DateTime(2031, 12, 23)), isTrue);
    });
  });

  group('K139: the amount', () {
    testWidgets('K139: "+" twice gives 3', (tester) async {
      final app = await openRegularWindow(tester, [storedEntry('Butter')]);

      await tapAmountMore(tester, 2);

      expect(amountShown(tester), 3);
      final item = await saveAndRead(tester, app);
      expect(item.repeatQuantity, 3);
    });

    testWidgets('K139: "−" at 1 stays 1', (tester) async {
      await openRegularWindow(tester, [storedEntry('Butter')]);

      await tapAmountLess(tester);

      expect(amountShown(tester), 1);
    });

    testWidgets('K139: at 999 "+" does nothing more', (tester) async {
      await openRegularWindow(tester, [storedEntry('Butter', quantity: 998)]);

      await tapAmountMore(tester, 3);

      expect(amountShown(tester), 999);
    });
  });

  group('K139: ways out', () {
    testWidgets('K139: "Alle 2 Wochen", amount 2, "Speichern": the row of the '
        'details shows it and it is stored', (tester) async {
      final app = await openRegularWindow(tester, [storedEntry('Butter')]);

      await tapPick(tester, 'Alle 2 Wochen');
      await tapAmountMore(tester);
      await tapAndSettle(tester, inWindow(find.text('Speichern')));

      expect(regularWindow, findsNothing);
      expect(find.byType(BottomSheet), findsOneWidget, reason: 'details stay');
      final words = paragraphTexts(
        tester,
        find.byType(BottomSheet),
      ).join(' | ').toLowerCase();
      expect(words, contains('2 stück'));
      expect(words, contains('alle 2 wochen'));
      expect(words, contains('6.1.'));
      final item = (await app.storedNamed('Butter'))!;
      expect(item.repeatEveryDays, 14);
      expect(item.repeatQuantity, 2);
      expect(sameDay(item.nextDueDate, DateTime(2027, 1, 6)), isTrue);
    });

    testWidgets('K139: "Nicht mehr regelmäßig kaufen" ends it, the entry '
        'stays', (tester) async {
      final app = await openRegularWindow(tester, [_milk()], name: 'Milch');

      await tapAndSettle(
        tester,
        inWindow(find.text('Nicht mehr regelmäßig kaufen')),
      );

      expect(regularWindow, findsNothing);
      expect(find.byType(BottomSheet), findsOneWidget);
      final words = paragraphTexts(
        tester,
        find.byType(BottomSheet),
      ).join(' | ').toLowerCase();
      expect(words, isNot(contains('alle 7')));
      expect(words, isNot(contains('jede woche')));
      expect(words, isNot(contains('2 stück')));
      final item = (await app.storedNamed('Milch'))!;
      expect(item.repeatEveryDays, 0);
      expect(item.isOpen, isTrue);
    });

    final ways = <String, Future<void> Function(WidgetTester)>{
      'tap ×': (t) => tapAndSettle(t, closeIconIn(regularWindow)),
      'system back': (t) async {
        await t.binding.handlePopRoute();
        await settle(t);
      },
      'tap beside the window': (t) async {
        await t.tapAt(const Offset(195, 20));
        await settle(t);
      },
      'drag the window down': (t) async {
        await t.fling(
          inWindow(find.text('Wie oft?')),
          const Offset(0, 600),
          1000,
        );
        await settle(t);
      },
    };
    for (final way in ways.entries) {
      testWidgets('K139: ${way.key}: nothing saved, details stay, the note '
          'field has no focus and no keyboard', (tester) async {
        final app = await openRegularWindow(tester, [storedEntry('Butter')]);
        await tapPick(tester, 'Alle 4 Wochen');

        await way.value(tester);

        expect(regularWindow, findsNothing);
        expect(find.byType(BottomSheet), findsOneWidget);
        expect((await app.storedNamed('Butter'))!.repeatEveryDays, 0);
        expect(
          tester.widget<TextField>(keyed(_field)).focusNode!.hasFocus,
          isFalse,
        );
        expect(tester.testTextInput.isVisible, isFalse);
      });
    }
  });

  group('K139: when saving fails', () {
    for (final stop in [false, true]) {
      testWidgets(
        'K139: ${stop ? '"Nicht mehr regelmäßig kaufen"' : '"Speichern"'}: '
        'the window stays with the error above "Speichern"',
        (tester) async {
          final app = await openRegularWindow(tester, [
            if (stop) _milk() else storedEntry('Butter'),
          ], name: stop ? 'Milch' : 'Butter');
          await tapPick(tester, 'Alle 4 Wochen');
          await tapAmountMore(tester);
          app.repository.saveAllShouldFail = true;

          await tapAndSettle(
            tester,
            inWindow(
              find.text(stop ? 'Nicht mehr regelmäßig kaufen' : 'Speichern'),
            ),
          );

          expect(regularWindow, findsOneWidget, reason: 'the window stays');
          final error = inWindow(
            find.text('Die Einkaufsliste konnte nicht gespeichert werden.'),
          );
          expect(error, findsOneWidget, reason: 'one error line inside it');
          final save = inWindow(find.text('Speichern'));
          final errorRect = tester.getRect(error);
          final saveRect = tester.getRect(save);
          expect(errorRect.bottom, lessThanOrEqualTo(saveRect.top));
          for (final element in inWindow(find.byType(RichText)).evaluate()) {
            final box = element.renderObject! as RenderBox;
            final y = box.localToGlobal(box.size.center(Offset.zero)).dy;
            final words = (element.widget as RichText).text.toPlainText();
            if (words.trim().isEmpty || words.contains('konnte nicht')) {
              continue;
            }
            expect(
              y < errorRect.top || y > saveRect.top,
              isTrue,
              reason: '"$words" stands between the error and "Speichern"',
            );
          }
          expect(await markedPicks(tester), ['Alle 4 Wochen']);
          expect(amountShown(tester), stop ? 3 : 2);
          expect(dateShown(tester), isNotNull);
        },
      );
    }
  });

  group('K139: where the window opens', () {
    testWidgets('K139: a favorite on the list has the row', (tester) async {
      await openRegularWindow(tester, [
        storedEntry('Butter', isFavorite: true),
      ]);

      expect(regularWindow, findsOneWidget);
    });

    testWidgets('K139: the sheet of a tray tile has no such row', (
      tester,
    ) async {
      await pumpTrayPage(
        tester,
        stored: [storedTicked('Zwiebel', at: hoursBefore(2))],
      );
      await longPressAndSettle(tester, trayTile('Zwiebel'));

      expect(sheetIsOpen, isTrue);
      expect(
        find.descendant(
          of: openSheet,
          matching: find.text('Regelmäßig kaufen'),
        ),
        findsNothing,
      );
    });
  });

  testWidgets('K139: text size 2.0 on 360 x 640: nothing cut, sentence whole, '
      'picks wrap, the buttons can be reached', (tester) async {
    const name = 'Eiweißbrot - Proteinkorn mit Leinsamen';
    await openRegularWindow(
      tester,
      [
        storedEntry(
          name,
          repeatEveryDays: 10,
          nextDueDate: DateTime(2027, 1, 2),
        ),
      ],
      name: name,
      width: 360,
      height: 640,
      textScale: 2,
    );

    expect(tester.takeException(), isNull, reason: 'no overflow');
    final sentence = find.byWidgetPredicate((widget) {
      if (widget is! RichText) return false;
      final words = plainWordsOf(widget.text.toPlainText());
      return words == '$name kommt dann von selbst wieder auf die Liste.';
    }, description: 'the sentence under the title, whole');
    expect(inWindow(sentence), findsOneWidget);
    expect(
      paintedLineCount(tester, inWindow(sentence)),
      greaterThan(1),
      reason: 'over several lines',
    );
    for (final element in inWindow(find.byType(RichText)).evaluate()) {
      final render = element.renderObject;
      if (render is! RenderParagraph) continue;
      expect(render.didExceedMaxLines, isFalse);
      expect(render.text.toPlainText(), isNot(contains('…')));
    }
    final rows = {
      for (final pick in regularPicks)
        tester.getTopLeft(inWindow(find.text(pick))).dy.round(),
    };
    expect(rows.length, greaterThan(2), reason: 'the picks wrap to more rows');
    for (final label in ['Speichern', 'Nicht mehr regelmäßig kaufen']) {
      final button = inWindow(find.text(label));
      await tester.ensureVisible(button);
      await settle(tester);
      expect(button.hitTestable(), findsOneWidget, reason: '"$label" reached');
    }
    expect(tester.takeException(), isNull);
  });
}

String plainWordsOf(String text) => text
    .replaceAll(RegExp('[  ]'), ' ')
    .replaceAll('\u00AD', '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
