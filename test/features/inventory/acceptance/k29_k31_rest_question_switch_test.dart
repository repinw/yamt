import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import 'rest_question_harness.dart';

// Source: K29, K30 and K31 in lib/features/inventory/CRITERIA.md, section
// "Turning off the rest question" (issue #1027). Every food that is picked or
// scanned is eaten into the diary through the completion of the product
// search hub; the rest question comes when less than the package is eaten.
//
// Not tested here (phone only, K30): the app closed and opened again, and a
// second phone signed in to the same account. The setting is not read from or
// written to the device preferences by these tests: they drive it through
// the question and the settings row only.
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

  testWidgets('K29: the rest question has the switch "Nicht mehr anzeigen" '
      'and the text "Gilt für alle Lebensmittel"', (tester) async {
    await pump(tester);
    await eatMagerquarkUntilQuestion(tester);

    expect(restQuestion(), findsOneWidget);
    expect(find.text('Nein'), findsOneWidget);
    expect(find.text('In den Vorrat'), findsOneWidget);
    expect(textHas('Nicht mehr anzeigen'), findsOneWidget);
    expect(textHas('Gilt für alle Lebensmittel'), findsOneWidget);
    expect(restQuestionSwitch(), findsOneWidget);
  });

  group('K30: with the switch on, how the question is closed', () {
    testWidgets('K30: "In den Vorrat": the 300 g go into the Vorrat, '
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

    testWidgets('K30: "Nein": no rest in the Vorrat, the diary entry is '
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

    testWidgets('K30: a tap outside the question counts: no rest in the '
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

    testWidgets('K30: "back" on the question counts: no rest in the '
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

  group('K30: while the question is off', () {
    Future<DirectDiaryEatApp> turnOff(WidgetTester tester) async {
      final app = await pump(tester);
      await eatMagerquarkUntilQuestion(tester);
      await switchOn(tester);
      await answerRestQuestion(tester, 'Nein');
      await letSnackBarRunOut(tester);
      return app;
    }

    testWidgets('K30: "Magerquark" again, 100 g: no question, entry saved, '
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

    testWidgets('K30: another food, "Skyr" (450 g), 150 g: no question, '
        'entry saved, nothing goes into the Vorrat', (tester) async {
      final app = await turnOff(tester);
      await startEatingStraightIntoDiary(tester, eatNowResult(skyr(), 150));

      expect(restQuestion(), findsNothing);
      expect(find.text('In den Vorrat'), findsNothing);
      expect(app.diary.entries, hasLength(2));
      await expectNoRestInVorrat(app);
    });
  });

  group('K31: the settings row "Rest-Frage nach dem Essen"', () {
    testWidgets('K31: never turned off: the row shows on, and the rest '
        'question shows', (tester) async {
      await pump(tester);
      final tile = await openRestQuestionRow(tester);
      expect(textHas('Rest-Frage nach dem Essen'), findsOneWidget);
      expect(tester.widget<Switch>(rowSwitch(tile)).value, isTrue);
      await closeSettings(tester);

      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsOneWidget);
    });

    testWidgets('K31: turned off with "Nicht mehr anzeigen": the row shows '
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
      expect(textHas('Nicht mehr anzeigen'), findsOneWidget);
      expect(restQuestionSwitch(), findsOneWidget);
    });

    testWidgets('K31: never turned off, row set to off: no rest question, '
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
  });
}
