// Source: K106 of lib/features/shoppinglist/CRITERIA.md (issue #1068): a note
// in the details sheet, with the picks 250 g, 500 g and 1 kg.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'regular_purchase_harness.dart';
import 'shopping_icons_harness.dart';

const _field = 'shopping_list_sheet_note_field';

Finder get _sheet => find.byType(BottomSheet);

Future<ShoppingAcceptance> _openHackfleisch(
  WidgetTester tester, {
  String? note,
}) async {
  final app = await pumpListPage(
    tester,
    stored: [storedEntry('Hackfleisch', note: note)],
  );
  await openEntrySheet(tester, 'Hackfleisch');
  return app;
}

Future<String?> _storedNote(ShoppingAcceptance app) async =>
    (await app.storedNamed('Hackfleisch'))?.note;

String _fieldText(WidgetTester tester) =>
    tester.widget<TextField>(keyed(_field)).controller?.text ?? '';

Future<void> _type(WidgetTester tester, String text) async {
  expect(keyed(_field), findsOneWidget, reason: 'the sheet has a note field');
  await tester.enterText(keyed(_field), text);
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K106: the sheet shows the note field and the picks', (
    tester,
  ) async {
    await _openHackfleisch(tester);

    expect(textIn(_sheet, 'Notiz, z. B. 500 g'), findsOneWidget);
    for (final pick in ['250 g', '500 g', '1 kg']) {
      expect(keyed('shopping_list_sheet_note_pick_$pick'), findsOneWidget);
      expect(textIn(_sheet, pick), findsWidgets);
    }
    expect(textIn(_sheet, 'Speichern'), findsNothing);
  });

  testWidgets('K106: a tap on "500 g" sets the note, the field and the tile', (
    tester,
  ) async {
    final app = await _openHackfleisch(tester);

    await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_500 g'));

    expect(await _storedNote(app), '500 g');
    expect(_fieldText(tester), '500 g');
    expect(paragraphTexts(tester, homeTile('Hackfleisch')), contains('500 g'));
  });

  testWidgets('K106: a pick replaces the note, it does not add to it', (
    tester,
  ) async {
    final app = await _openHackfleisch(tester, note: 'die magere');

    await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_250 g'));

    expect(await _storedNote(app), '250 g');
    expect(_fieldText(tester), '250 g');
  });

  testWidgets('K106: typed "die magere" and OK on the keyboard sets the '
      'note', (tester) async {
    final app = await _openHackfleisch(tester);

    await _type(tester, 'die magere');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(await _storedNote(app), 'die magere');
  });

  testWidgets('K106: typed "die magere" and the sheet closed with × while '
      'the keyboard is open keeps the note', (tester) async {
    final app = await _openHackfleisch(tester);

    await _type(tester, 'die magere');
    await setKeyboardInset(tester, 300);
    await tapAndSettle(tester, closeIconIn(_sheet).first);

    expect(_sheet, findsNothing);
    expect(await _storedNote(app), 'die magere');
  });

  testWidgets('K106: typed "die magere" and "Fertig" keeps the note', (
    tester,
  ) async {
    final app = await _openHackfleisch(tester);

    await _type(tester, 'die magere');
    await tapAndSettle(tester, keyed('shopping_list_sheet_done'));

    expect(_sheet, findsNothing);
    expect(await _storedNote(app), 'die magere');
  });

  testWidgets('K106: a cleared field leaves no note', (tester) async {
    final app = await _openHackfleisch(tester, note: '500 g');

    await _type(tester, '');
    await tapAndSettle(tester, keyed('shopping_list_sheet_done'));

    expect(await _storedNote(app), anyOf(isNull, isEmpty));
    expect(
      paragraphTexts(
        tester,
        homeTile('Hackfleisch'),
      ).where((text) => !isNameText(text, 'Hackfleisch')),
      isEmpty,
    );
  });

  testWidgets('K106, F5: a typed "  500 g  " is the note "500 g"', (
    tester,
  ) async {
    final app = await _openHackfleisch(tester);

    await _type(tester, '  500 g  ');
    await tapAndSettle(tester, keyed('shopping_list_sheet_done'));

    expect(await _storedNote(app), '500 g');
  });

  group('K106: a note another member sets while the sheet is open', () {
    /// Another member sets [note] on "Hackfleisch"; it arrives through the
    /// repository stream.
    Future<void> otherMemberSets(
      WidgetTester tester,
      ShoppingAcceptance app,
      String note,
    ) async {
      final current = (await app.storedNamed('Hackfleisch'))!;
      app.repository.emitWatchItems([current.copyWith(note: note)]);
      await settle(tester);
    }

    testWidgets('K106: the sheet had no note: the field shows "1 kg" and '
        '"Fertig" keeps it', (tester) async {
      final app = await _openHackfleisch(tester);

      await otherMemberSets(tester, app, '1 kg');

      expect(_sheet, findsOneWidget);
      expect(_fieldText(tester), '1 kg');
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      expect(await _storedNote(app), '1 kg');
    });

    testWidgets('K106: the sheet had "500 g": the field shows "1 kg" and '
        '"Fertig" keeps it', (tester) async {
      final app = await _openHackfleisch(tester, note: '500 g');

      await otherMemberSets(tester, app, '1 kg');

      expect(_sheet, findsOneWidget);
      expect(_fieldText(tester), '1 kg');
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      expect(await _storedNote(app), '1 kg');
    });

    testWidgets('K106: a failed save keeps what I typed in the field, and '
        '"Fertig" saves it later', (tester) async {
      final app = await _openHackfleisch(tester);
      final hold = Completer<void>();
      app.repository
        ..holdSave = hold
        ..saveAllShouldFail = true;

      await _type(tester, 'die magere');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      hold.complete();
      app.repository.holdSave = null;
      await settle(tester);

      expect(
        find.text('Die Einkaufsliste konnte nicht gespeichert werden.'),
        findsOneWidget,
      );
      expect(_fieldText(tester), 'die magere');
      app.repository.saveAllShouldFail = false;
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      expect(await _storedNote(app), 'die magere');
    });

    testWidgets('K106: my saved note, then the note of another member: the '
        'field shows "1 kg" and "Fertig" keeps it', (tester) async {
      final app = await _openHackfleisch(tester);
      await _type(tester, 'die magere');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(await _storedNote(app), 'die magere');

      await otherMemberSets(tester, app, '1 kg');

      expect(_fieldText(tester), '1 kg');
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      expect(await _storedNote(app), '1 kg');
    });

    testWidgets('K106: I have typed "die magere" and not left the field: '
        'closing keeps what I typed', (tester) async {
      final app = await _openHackfleisch(tester);
      await _type(tester, 'die magere');

      await otherMemberSets(tester, app, '1 kg');

      expect(_fieldText(tester), 'die magere');
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      expect(await _storedNote(app), 'die magere');
    });
  });

  group('K106: the note changed again while a save still runs', () {
    Future<void> release(
      WidgetTester tester,
      ShoppingAcceptance app,
      Completer<void> hold,
    ) async {
      hold.complete();
      app.repository.holdSave = null;
      await settle(tester);
    }

    testWidgets('K106: "500 g", picked "1 kg" and "500 g" again: the note '
        'stays "500 g"', (tester) async {
      final app = await _openHackfleisch(tester, note: '500 g');
      final hold = Completer<void>();
      app.repository.holdSave = hold;

      await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_1 kg'));
      await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_500 g'));
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      await release(tester, app, hold);

      expect(await _storedNote(app), '500 g');
    });

    testWidgets('K106: no note, picked "500 g", "1 kg" and "500 g" again: '
        'the note is "500 g"', (tester) async {
      final app = await _openHackfleisch(tester);
      final hold = Completer<void>();
      app.repository.holdSave = hold;

      await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_500 g'));
      await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_1 kg'));
      await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_500 g'));
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      await release(tester, app, hold);

      expect(await _storedNote(app), '500 g');
    });

    testWidgets('K106: no note, picked "500 g" and cleared the field: no '
        'note is stored', (tester) async {
      final app = await _openHackfleisch(tester);
      final hold = Completer<void>();
      app.repository.holdSave = hold;

      await tapAndSettle(tester, keyed('shopping_list_sheet_note_pick_500 g'));
      await _type(tester, '');
      await tapAndSettle(tester, keyed('shopping_list_sheet_done'));
      await release(tester, app, hold);

      expect(await _storedNote(app), anyOf(isNull, isEmpty));
    });
  });

  group('K106: after a window opened from the sheet closes, the note field '
      'has no focus and no keyboard comes up', () {
    bool fieldHasFocus(WidgetTester tester) =>
        tester.widget<TextField>(keyed(_field)).focusNode!.hasFocus;

    // The note field is tapped, "die magere" is typed, and the keyboard is
    // closed the way the back button does it: the field keeps the focus, only
    // the keyboard goes.
    Future<void> typeAndCloseKeyboard(WidgetTester tester) async {
      await tester.tap(keyed(_field));
      await settle(tester);
      await _type(tester, 'die magere');
      expect(tester.testTextInput.isVisible, isTrue, reason: 'keyboard is up');
      tester.testTextInput.hide();
      await settle(tester);
      expect(fieldHasFocus(tester), isTrue, reason: 'the field keeps focus');
      expect(tester.testTextInput.isVisible, isFalse);
    }

    void expectQuiet(WidgetTester tester) {
      expect(_sheet, findsOneWidget, reason: 'back in the details sheet');
      expect(fieldHasFocus(tester), isFalse, reason: 'the field has no focus');
      expect(
        tester.testTextInput.isVisible,
        isFalse,
        reason: 'no keyboard comes up by itself',
      );
      expect(_fieldText(tester), 'die magere', reason: 'the note is kept');
    }

    // K106/K139: the window has no "Abbrechen"; it closes with ×,
    // "Speichern", back, or a tap beside it.
    for (final way in ['its ×', '"Speichern"', 'back', 'a tap beside it']) {
      testWidgets('K106: "Regelmäßig kaufen" closed by $way', (tester) async {
        final app = await _openHackfleisch(tester);
        await typeAndCloseKeyboard(tester);

        await tapAndSettle(tester, keyed('shopping_list_sheet_schedule'));
        expect(
          regularWindow,
          findsOneWidget,
          reason: 'the window "Regelmäßig kaufen" is open',
        );
        switch (way) {
          case 'its ×':
            await tapAndSettle(tester, closeIconIn(regularWindow).first);
          case '"Speichern"':
            await tapAndSettle(tester, inWindow(find.text('Speichern')));
          case 'back':
            await tester.binding.handlePopRoute();
            await settle(tester);
          default:
            await tester.tapAt(const Offset(5, 5));
            await settle(tester);
        }

        expect(regularWindow, findsNothing);
        expectQuiet(tester);
        expect(await _storedNote(app), 'die magere');
      });
    }

    testWidgets('K106: "Von der Liste nehmen" asked and kept: the note field '
        'has no focus and no keyboard comes up', (tester) async {
      final app = await _openHackfleisch(tester);
      await tester.tap(keyed(_field));
      await settle(tester);
      await _type(tester, 'die magere');
      // Before the tap the field has the focus and the keyboard is up, so the
      // checks below can fail.
      expect(fieldHasFocus(tester), isTrue, reason: 'the field has focus');
      expect(tester.testTextInput.isVisible, isTrue, reason: 'keyboard is up');

      await tapAndSettle(tester, find.text('Von der Liste nehmen'));
      expect(find.byKey(AppConfirmDialog.safeKey), findsOneWidget);
      await leaveQuestionBy(tester, QuestionWayOut.safeButton);

      expect(find.byKey(AppConfirmDialog.safeKey), findsNothing);
      expectQuiet(tester);
      expect(await _storedNote(app), 'die magere');
      expect(await app.storedNamed('Hackfleisch'), isNotNull);
    });

    for (final way in ['its ×', 'back', 'a tap beside it']) {
      testWidgets('K106: "Icon ändern" closed by $way', (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          final world = await pumpShoppingWithIcons(
            tester,
            server: FakeItemIconServer(),
            items: [iconEntry('Hackfleisch')],
          );
          await openEntrySheet(tester, 'Hackfleisch');
          await typeAndCloseKeyboard(tester);

          await tapAndSettle(
            tester,
            find
                .descendant(
                  of: _sheet,
                  matching: find.bySemanticsLabel('Icon ändern'),
                )
                .first,
          );
          final iconSheet = find.ancestor(
            of: find.text('Welches Icon passt?'),
            matching: find.byType(BottomSheet),
          );
          expect(iconSheet, findsOneWidget, reason: '"Icon ändern" is open');
          switch (way) {
            case 'its ×':
              await tapAndSettle(tester, closeIconIn(iconSheet).first);
            case 'back':
              await tester.binding.handlePopRoute();
              await settle(tester);
            default:
              await tester.tapAt(const Offset(5, 5));
              await settle(tester);
          }

          expect(iconSheet, findsNothing);
          expectQuiet(tester);
          expect((await world.storedNamed('Hackfleisch'))?.note, 'die magere');
        } finally {
          semantics.dispose();
        }
      });
    }
  });

  testWidgets(
    'K106: the note field is filled, framed all round, with its label '
    'inside',
    (tester) async {
      await _openHackfleisch(tester);

      final decoration = tester
          .widget<InputDecorator>(
            find.descendant(
              of: keyed(_field),
              matching: find.byType(InputDecorator),
            ),
          )
          .decoration;
      expect(decoration.filled, isTrue);
      expect(decoration.enabledBorder, isA<OutlineInputBorder>());
      expect(
        decoration.enabledBorder!.isOutline,
        isFalse,
        reason: 'the label stands inside the field, not on its line',
      );
      expect(decoration.focusedBorder, isA<OutlineInputBorder>());
      expect(
        find.descendant(
          of: keyed(_field),
          matching: find.byType(InputDecorator),
        ),
        // A frame with a gap is drawn as an open path, not as a rounded box.
        paints..something(
          (method, arguments) =>
              method == #drawRRect &&
              (arguments[1] as Paint).style == PaintingStyle.stroke,
        ),
        reason: 'the frame has no gap behind the label',
      );
    },
  );

  testWidgets('K138: with the keyboard open "Fertig" shows whole above it or '
      'not at all, whatever the keyboard height', (tester) async {
    await pumpListPage(
      tester,
      stored: [
        storedEntry(
          'Hackfleisch',
          repeatEveryDays: 10,
          repeatQuantity: 2,
          nextDueDate: DateTime(2027, 1, 2),
        ),
      ],
      width: 360,
      height: 780,
    );
    await openEntrySheet(tester, 'Hackfleisch');
    await tester.tap(keyed(_field));
    await settle(tester);

    for (var inset = 220.0; inset <= 380; inset += 10) {
      await setKeyboardInset(tester, inset);
      final done = find.text('Fertig');
      if (done.evaluate().isEmpty) continue;
      final button = tester.getRect(
        find.ancestor(of: done, matching: find.byType(FilledButton)),
      );
      final keyboard = 780 - inset;
      expect(
        button.bottom <= keyboard || button.top >= keyboard,
        isTrue,
        reason: 'keyboard $inset dp: "Fertig" $button is cut at $keyboard',
      );
    }
  });
}
