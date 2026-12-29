import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'rest_question_harness.dart';

// Source: K48, K49, K50 and K51 in lib/features/inventory/CRITERIA.md, section
// "Turning off the rest question" (issue #1027). Every food that is picked or
// scanned is eaten into the diary through the completion of the product
// search hub; the rest question comes when less than the package is eaten.
//
// Not tested here (phone only, K49): the app closed and opened again, and a
// second phone signed in to the same account. The setting is kept with the
// account, not on the device; these tests drive it through the question and
// the settings row only.
void main() {
  Future<DirectDiaryEatApp> pump(WidgetTester tester) =>
      pumpDirectDiaryEat(tester, extraOverrides: settingsPageOverrides());

  Future<void> switchOn(WidgetTester tester) async {
    await tester.tap(restQuestionSwitch());
    await tester.pump();
    expect(tester.widget<Switch>(restQuestionSwitch()).value, isTrue);
  }

  Future<void> closeByTapOutside(WidgetTester tester) async {
    await tester.tapAt(const Offset(5, 5));
    await settleDirectEat(tester);
  }

  Future<void> closeByBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settleDirectEat(tester);
  }

  Future<int> magerquarkInVorrat(DirectDiaryEatApp app) async {
    final rows = await app.vorrat.readAll();
    return rows
        .where((item) => item.name == 'Magerquark')
        .fold<int>(0, (sum, item) => sum + item.currentAmount);
  }

  testWidgets('K48: the title names rest and food', (tester) async {
    await pump(tester);
    await eatMagerquarkUntilQuestion(tester);

    expect(
      restQuestionTitle('300 g Magerquark übrig – in den Vorrat?'),
      findsOneWidget,
    );
    expect(textHas('Soll der Rest'), findsNothing);
  });

  testWidgets('K48: buttons "Nein" then "In den Vorrat" side by side, '
      'under the title', (tester) async {
    await pump(tester);
    await eatMagerquarkUntilQuestion(tester);

    final title = tester.getCenter(restQuestion());
    final no = tester.getCenter(find.text('Nein'));
    final yes = tester.getCenter(find.text('In den Vorrat'));
    expect(no.dx, lessThan(yes.dx));
    expect((no.dy - yes.dy).abs(), lessThan(2));
    expect(no.dy, greaterThan(title.dy));
  });

  testWidgets('K48: below the buttons: a divider, then the switch row '
      '"Nicht mehr fragen" with "Gilt für alle Lebensmittel" under it and '
      'the switch on the right', (tester) async {
    await pump(tester);
    await eatMagerquarkUntilQuestion(tester);

    final buttonsY = tester.getCenter(find.text('In den Vorrat')).dy;
    final label = tester.getCenter(restQuestionSwitchLabel());
    final hint = tester.getCenter(textHas('Gilt für alle Lebensmittel'));
    final toggle = tester.getCenter(restQuestionSwitch());
    final divider = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(Divider),
    );
    expect(divider, findsOneWidget);
    final dividerY = tester.getCenter(divider).dy;

    expect(dividerY, greaterThan(buttonsY));
    expect(label.dy, greaterThan(dividerY));
    expect(hint.dy, greaterThan(label.dy));
    expect(toggle.dx, greaterThan(label.dx));
    expect(textHas('Nicht mehr anzeigen'), findsNothing);
  });

  group('K49: with the switch on, how the question is closed', () {
    testWidgets('K49: "In den Vorrat": the 300 g go into the Vorrat, '
        'the diary entry is saved, the question is off', (tester) async {
      final app = await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await answerRestQuestion(tester, 'In den Vorrat');

      expect(app.diary.entries, hasLength(1));
      expect(await magerquarkInVorrat(app), 300);

      await letSnackBarRunOut(tester);
      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsNothing);
    });

    testWidgets('K49: "Nein": no rest in the Vorrat, the diary entry is '
        'saved, the question is off', (tester) async {
      final app = await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await answerRestQuestion(tester, 'Nein');

      expect(app.diary.entries, hasLength(1));
      await expectNoRestInVorrat(app);

      await letSnackBarRunOut(tester);
      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsNothing);
    });

    testWidgets('K49: a tap outside the question counts: no rest in the '
        'Vorrat, the question is off', (tester) async {
      final app = await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await closeByTapOutside(tester);

      expect(restQuestion(), findsNothing);
      expect(app.diary.entries, hasLength(1));
      await expectNoRestInVorrat(app);

      await letSnackBarRunOut(tester);
      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsNothing);
    });

    testWidgets('K49: "back" on the question counts: no rest in the '
        'Vorrat, the question is off', (tester) async {
      final app = await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await closeByBack(tester);

      expect(restQuestion(), findsNothing);
      expect(app.diary.entries, hasLength(1));
      await expectNoRestInVorrat(app);

      await letSnackBarRunOut(tester);
      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsNothing);
    });
  });

  group('K49: while the question is off', () {
    Future<DirectDiaryEatApp> turnOff(WidgetTester tester) async {
      final app = await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await answerRestQuestion(tester, 'Nein');
      await letSnackBarRunOut(tester);
      return app;
    }

    testWidgets('K49: "Magerquark" again, 100 g: no question, entry saved, '
        'nothing goes into the Vorrat', (tester) async {
      final app = await turnOff(tester);
      await startEatingStraightIntoDiary(
        tester,
        eatNowResult(magerquark(), 100),
      );

      expect(restQuestion(), findsNothing);
      expect(find.text('In den Vorrat'), findsNothing);
      expect(app.diary.entries, hasLength(2));
      await expectNoRestInVorrat(app);
    });

    testWidgets('K49: another food, "Skyr" (450 g), 150 g: no question, '
        'entry saved, nothing goes into the Vorrat', (tester) async {
      final app = await turnOff(tester);
      await startEatingStraightIntoDiary(tester, eatNowResult(skyr(), 150));

      expect(restQuestion(), findsNothing);
      expect(find.text('In den Vorrat'), findsNothing);
      expect(app.diary.entries, hasLength(2));
      await expectNoRestInVorrat(app);
    });
  });

  group('K50: the settings row "Rest-Frage nach dem Essen"', () {
    testWidgets('K50: never turned off: the row shows on, and the rest '
        'question shows', (tester) async {
      await pump(tester);
      final tile = await openRestQuestionRow(tester);
      expect(textHas('Rest-Frage nach dem Essen'), findsOneWidget);
      expect(tester.widget<Switch>(rowSwitch(tile)).value, isTrue);
      await closeSettings(tester);

      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsOneWidget);
    });

    testWidgets('K50: turned off with "Nicht mehr fragen": the row shows '
        'off; set to on, the question shows again with the switch', (
      tester,
    ) async {
      await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await answerRestQuestion(tester, 'Nein');
      await letSnackBarRunOut(tester);

      final tile = await openRestQuestionRow(tester);
      expect(tester.widget<Switch>(rowSwitch(tile)).value, isFalse);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(rowSwitch(tile)).value, isTrue);
      await closeSettings(tester);

      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsOneWidget);
      expect(restQuestionSwitchLabel(), findsOneWidget);
      expect(restQuestionSwitchIsOn(tester), isFalse);
    });

    testWidgets('K50: never turned off, row set to off: no rest question, '
        'only the 200 g are saved', (tester) async {
      final app = await pump(tester);
      final tile = await openRestQuestionRow(tester);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(rowSwitch(tile)).value, isFalse);
      await closeSettings(tester);

      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsNothing);
      expect(app.diary.entries, hasLength(1));
      await expectNoRestInVorrat(app);
    });

    testWidgets(
      'K50: the row sits in "Fragen und Erinnerungen" with its subtitle, '
      'after "Darstellung" and before "App"',
      (tester) async {
        useTallScreen(tester);
        await pump(tester);
        final tile = await openRestQuestionRow(tester);

        expect(
          textHas(
            'Nach dem Essen fragen, ob der Rest einer Packung in den '
            'Vorrat kommt',
          ),
          findsOneWidget,
        );
        final titles = tester
            .widgetList<SettingsSection>(find.byType(SettingsSection))
            .map((section) => section.title)
            .toList();
        final personal = titles.indexOf('Fragen und Erinnerungen');
        expect(personal, isNonNegative);
        expect(personal, titles.indexOf('Darstellung') + 1);
        expect(titles.indexOf('App'), greaterThan(personal));
        expect(
          find.descendant(
            of: find.byKey(SettingsPageKeys.questionsRemindersSection),
            matching: tile,
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byWidgetPredicate(
              (widget) => widget is SettingsSection && widget.title == 'App',
            ),
            matching: tile,
          ),
          findsNothing,
        );
      },
    );
  });

  group('K51: the switch "Nicht mehr fragen" is off at every open', () {
    testWidgets('K51: first rest question ever: off', (tester) async {
      await pump(tester);
      await eatMagerquarkUntilQuestion(tester);

      expect(restQuestionSwitchLabel(), findsOneWidget);
      expect(restQuestionSwitchIsOn(tester), isFalse);
    });

    testWidgets('K51: after "Nein" with the switch untouched, the question '
        'for "Skyr" (rest 300 g): off', (tester) async {
      await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await answerRestQuestion(tester, 'Nein');
      await letSnackBarRunOut(tester);
      await eatSkyrUntilQuestion(tester);

      expect(
        restQuestionTitle('300 g Skyr übrig – in den Vorrat?'),
        findsOneWidget,
      );
      expect(restQuestionSwitchIsOn(tester), isFalse);
    });

    testWidgets('K51: switch on and off again, then "In den Vorrat": the '
        'next question has it off', (tester) async {
      await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await tester.tap(restQuestionSwitch());
      await tester.pump();
      expect(restQuestionSwitchIsOn(tester), isFalse);
      await answerRestQuestion(tester, 'In den Vorrat');
      await letSnackBarRunOut(tester);
      await eatMagerquarkUntilQuestion(tester);

      expect(restQuestion(), findsOneWidget);
      expect(restQuestionSwitchIsOn(tester), isFalse);
    });

    testWidgets('K51: turned off with the switch, on again in the '
        'settings: the question has it off', (tester) async {
      await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await answerRestQuestion(tester, 'Nein');
      await letSnackBarRunOut(tester);
      final tile = await openRestQuestionRow(tester);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      await closeSettings(tester);
      await eatMagerquarkUntilQuestion(tester);

      expect(restQuestion(), findsOneWidget);
      expect(restQuestionSwitchIsOn(tester), isFalse);
    });
  });
}
