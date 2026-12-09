import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../../../helpers/memory_app_preferences.dart';
import 'rest_question_harness.dart';

// Source: K11, K12 and K13 in lib/features/inventory/CRITERIA.md, section
// "Turning off the rest question" (issue #1027). Every food that is picked or
// scanned is eaten into the diary through the completion of the product
// search hub; the rest question comes when less than the package is eaten.
//
// Vorschlag, User fragen (open questions of the criteria, provisional):
// - the text at the switch contains "alle Lebensmittel";
// - with the question off, the rest is handled like "Nein" (only the eaten
//   amount is saved, nothing goes into the Vorrat);
// - the settings row has the key SettingsPageKeys.restToStockQuestionTile
//   (on = the question shows), is always there, and the setting is stored per
//   device in the app preferences.
void main() {
  testWidgets('K11: the rest question has the switch "Nicht mehr anzeigen" '
      'for all foods, off at first', (tester) async {
    await pumpDirectDiaryEat(tester);
    await eatMagerquarkUntilQuestion(tester);

    expect(restQuestion(), findsOneWidget);
    expect(find.text('Nein'), findsOneWidget);
    expect(find.text('In den Vorrat'), findsOneWidget);
    expect(textHas('Nicht mehr anzeigen'), findsOneWidget);
    // Vorschlag, User fragen: "... gilt für alle Lebensmittel".
    expect(textHas('alle Lebensmittel'), findsOneWidget);
    expect(restQuestionSwitch(), findsOneWidget);
    // Vorschlag: the switch is off each time the question shows.
    expect(tester.widget<Switch>(restQuestionSwitch()).value, isFalse);
  });

  group('K12: with the switch on, the question never shows again', () {
    Future<void> turnOffWithNein(
      WidgetTester tester,
      MemoryAppPreferences preferences,
    ) async {
      final app = await pumpDirectDiaryEat(tester, preferences: preferences);
      await eatMagerquarkUntilQuestion(tester);
      expect(restQuestion(), findsOneWidget);
      await tester.tap(restQuestionSwitch());
      await tester.pump();
      await answerRestQuestion(tester, 'Nein');
      expect(restQuestion(), findsNothing);
      expect(app.diary.entries, hasLength(1));
    }

    testWidgets('K12: "Magerquark" again: no rest question', (tester) async {
      final app = await pumpDirectDiaryEat(tester);
      await eatMagerquarkUntilQuestion(tester);
      await tester.tap(restQuestionSwitch());
      await tester.pump();
      await answerRestQuestion(tester, 'Nein');

      await letSnackBarRunOut(tester);
      await eatMagerquarkUntilQuestion(tester);

      expect(restQuestion(), findsNothing);
      expect(find.text('In den Vorrat'), findsNothing);
      expect(app.diary.entries, hasLength(2), reason: 'both eats are saved');
      // Vorschlag: as with "Nein", no rest goes into the Vorrat.
      await expectNoRestInVorrat(app);
    });

    testWidgets('K12: another food, "Skyr" (450 g), 150 g: no rest question', (
      tester,
    ) async {
      final app = await pumpDirectDiaryEat(tester);
      await eatMagerquarkUntilQuestion(tester);
      await tester.tap(restQuestionSwitch());
      await tester.pump();
      await answerRestQuestion(tester, 'Nein');

      await letSnackBarRunOut(tester);
      await startEatingStraightIntoDiary(tester, eatNowResult(skyr(), 150));

      expect(restQuestion(), findsNothing);
      expect(find.text('In den Vorrat'), findsNothing);
      expect(app.diary.entries, hasLength(2));
      await expectNoRestInVorrat(app);
    });

    testWidgets('K12: the app rebuilt on the same stored setting: no rest '
        'question for any food', (tester) async {
      final preferences = MemoryAppPreferences();
      await turnOffWithNein(tester, preferences);

      await tester.pumpWidget(const SizedBox.shrink());
      final app = await pumpDirectDiaryEat(tester, preferences: preferences);
      await startEatingStraightIntoDiary(tester, eatNowResult(skyr(), 150));

      expect(restQuestion(), findsNothing);
      expect(app.diary.entries, hasLength(1));
      await expectNoRestInVorrat(app);
    });
  });

  group('K13: in the settings the question can be switched on again', () {
    testWidgets('K13: the settings row is on while the question was never '
        'turned off', (tester) async {
      await pumpSettings(tester, MemoryAppPreferences());

      final tile = find.byKey(SettingsPageKeys.restToStockQuestionTile);
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tile, findsOneWidget);
      expect(
        tester
            .widget<Switch>(
              find.descendant(of: tile, matching: find.byType(Switch)),
            )
            .value,
        isTrue,
      );
    });

    testWidgets('K13: turned off with "Nicht mehr anzeigen", then switched on '
        'in the settings: the question shows again with the switch', (
      tester,
    ) async {
      final preferences = MemoryAppPreferences();
      await pumpDirectDiaryEat(tester, preferences: preferences);
      await eatMagerquarkUntilQuestion(tester);
      await tester.tap(restQuestionSwitch());
      await tester.pump();
      await answerRestQuestion(tester, 'Nein');

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpSettings(tester, preferences);
      final tile = find.byKey(SettingsPageKeys.restToStockQuestionTile);
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final rowSwitch = find.descendant(
        of: tile,
        matching: find.byType(Switch),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(rowSwitch).value, isFalse);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(rowSwitch).value, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpDirectDiaryEat(tester, preferences: preferences);
      await eatMagerquarkUntilQuestion(tester);

      expect(restQuestion(), findsOneWidget);
      expect(textHas('Nicht mehr anzeigen'), findsOneWidget);
      expect(restQuestionSwitch(), findsOneWidget);
    });
  });
}
