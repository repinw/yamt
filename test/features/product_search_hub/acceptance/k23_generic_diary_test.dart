// K23, K24, K26, K27, K30 for generic foods in the way in Essen: what the
// plus takes, how the bar and the list name the food, and what "Ins
// Tagebuch" writes.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

/// Types [word] and taps the plus of [row].
Future<void> collectTyped(WidgetTester tester, String word, String row) async {
  await typeSearch(tester, word);
  await collect(tester, row);
}

Future<CollectApp> openEssen(WidgetTester tester) async {
  return await openCollecting(
    tester,
    essen,
    theme: AppTheme.light(),
    off: await serverWith(
      eaten: [
        serverApfel,
        serverBanane,
        serverReisGekocht,
        serverReisRoh,
        serverMilch,
        serverMilchFettarm,
        serverZimt,
      ],
      perWord: true,
    ),
  );
}

void main() {
  setUpAll(loadAppFonts);

  group('K23 what the plus takes in the diary', () {
    for (final (word, row, line1, kcal) in [
      ('Apfel', 'Apfel', 'Apfel, 90 g', '52 kcal'),
      ('Banane', 'Banane', 'Banane, 120 g', '95 kcal'),
      ('Reis', 'Reis, gekocht', 'Reis, gekocht, 160 g', '187 kcal'),
      ('Milch', 'Milch, 3,5 % Fett', 'Milch, 3,5 % Fett, 150 ml', '93 kcal'),
      ('Zimt', 'Zimt', 'Zimt, 8 g', '21 kcal'),
    ]) {
      searchTest('K23: the plus on $row takes $line1 and never asks', (
        tester,
      ) async {
        await openEssen(tester);
        await collectTyped(tester, word, row);

        expect(
          find.text(barTextOf(line1)),
          findsOneWidget,
          reason: 'bar, line 1',
        );
        expect(find.text(kcal), findsOneWidget, reason: 'bar, line 2');
        expect(find.text('Ins Tagebuch'), findsOneWidget);
      });
    }
  });

  group('K24 to K27 the bar and the list name a generic food', () {
    searchTest('K24: Apfel, then Reis, gekocht: the bar names the last food '
        'and sums up', (tester) async {
      await openEssen(tester);
      await collectTyped(tester, 'Apfel', 'Apfel');
      await collectTyped(tester, 'Reis', 'Reis, gekocht');

      expect(barOf(2), findsWidgets);
      expect(find.text(barText('Reis, gekocht', '160 g')), findsOneWidget);
      expect(find.text('zusammen 239 kcal'), findsOneWidget);
    });

    searchTest('K26: the list names the foods as their rows did, and the '
        'sums follow an amount that changes', (tester) async {
      await openEssen(tester);
      await collectTyped(tester, 'Apfel', 'Apfel');
      await collectTyped(tester, 'Reis', 'Reis, gekocht');
      await openList(tester, 2);

      expect(find.text('Apfel'), findsOneWidget);
      expect(find.text('Reis, gekocht'), findsOneWidget);
      expect(find.text('Ins Tagebuch 239 kcal'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Menge Apfel ändern'));
      await settle(tester);
      await typeInSheet(tester, '180');
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);

      expect(find.text('180 g'), findsOneWidget);
      expect(find.text('104 kcal'), findsOneWidget);
      expect(find.text('Ins Tagebuch 292 kcal'), findsOneWidget);
    });

    searchTest('K26: an empty amount of Reis, gekocht keeps "Ins Tagebuch" '
        'from being tapped', (tester) async {
      await openEssen(tester);
      await collectTyped(tester, 'Apfel', 'Apfel');
      await collectTyped(tester, 'Reis', 'Reis, gekocht');
      await openList(tester, 2);

      await tester.tap(find.bySemanticsLabel('Menge Reis, gekocht ändern'));
      await settle(tester);
      await typeInSheet(tester, '');
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);

      final button = find.textContaining('Ins Tagebuch');
      expect(button, findsOneWidget);
      expect(buttonEnabled(tester, button), isFalse);
    });

    searchTest('K27: "x" takes Reis, gekocht out, the sums go down and its '
        'plus shows again', (tester) async {
      await openEssen(tester);
      await collectTyped(tester, 'Apfel', 'Apfel');
      await collectTyped(tester, 'Reis', 'Reis, gekocht');
      await openList(tester, 2);

      await tester.tap(find.bySemanticsLabel('Reis, gekocht entfernen'));
      await settle(tester);

      expect(find.text('Ins Tagebuch 52 kcal'), findsOneWidget);
      expect(find.text('Reis, gekocht'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Zurück zur Suche'));
      await settle(tester);
      await typeSearch(tester, 'Reis');
      expect(plusOf('Reis, gekocht'), findsOneWidget);
    });
  });

  group('K30 "Ins Tagebuch" with generic foods', () {
    searchTest('K30: Apfel 90 g and Reis, gekocht 160 g stand in the diary '
        'with their row names, the Vorrat holds nothing of them', (
      tester,
    ) async {
      final app = await openEssen(tester);
      await collectTyped(tester, 'Apfel', 'Apfel');
      await collectTyped(tester, 'Reis', 'Reis, gekocht');
      expect(app.diary.entries, isEmpty, reason: 'nothing before the tap');

      await tester.tap(find.text('Ins Tagebuch'));
      await settle(tester);

      final entries = {for (final e in app.diary.entries) e.name: e};
      expect(entries.keys, unorderedEquals(['Apfel', 'Reis, gekocht']));
      expect(entries['Apfel']!.consumedAmount, 90);
      expect(entries['Apfel']!.totalKcal, closeTo(52.2, 0.1));
      expect(entries['Reis, gekocht']!.consumedAmount, 160);
      expect(entries['Reis, gekocht']!.totalKcal, closeTo(187.2, 0.1));
      expect(entries['Apfel']!.consumedUnit, ConsumedUnit.grams);
      expect(
        app.vorrat.items.where((i) => i.currentAmount > 0),
        isEmpty,
        reason: 'nothing of them is left in the Vorrat',
      );
    });
  });
}
