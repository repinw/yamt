// K31 (round 3 of #940, Fund F19): the safe button of "Gesammeltes
// verwerfen?" reads "Weiter sammeln", and it fits on one line on a 384 dp
// phone at text size 1.0.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K31: leaving with 2 collected ($way): "Verwerfen" and '
        '"Weiter sammeln" on one line, never "Weiter bearbeiten"', (
      tester,
    ) async {
      await openRound3(
        tester,
        way == 'Essen' ? essenSnack : ways['Vorrat']!,
        theme: AppTheme.light(),
        vorrat: [
          vorratFood('Skyr', weight: '500 g', serving: 100),
          vorratFood('Quark', weight: '500 g', serving: 100),
        ],
      );
      await typeAndCollect(tester, 'Skyr', 'Skyr');
      await typeAndCollect(tester, 'Quark', 'Quark');
      await tester.tap(find.bySemanticsLabel('Zurück').first);
      await settle(tester);

      expect(find.text('Gesammeltes verwerfen?'), findsOneWidget);
      expect(find.text('Verwerfen'), findsOneWidget);
      expect(find.text('Weiter sammeln'), findsOneWidget);
      expect(find.text('Weiter bearbeiten'), findsNothing, reason: 'was it');
      expect(find.text('OK'), findsNothing);
      expect(find.text('Abbrechen'), findsNothing);
      final safe = tester.getRect(find.text('Weiter sammeln'));
      final deed = tester.getRect(find.text('Verwerfen'));
      expect(
        safe.height,
        closeTo(deed.height, 1),
        reason: '"Weiter sammeln" is on one line',
      );
    });
  }

  searchTest('K31: "Weiter sammeln" keeps everything collected', (
    tester,
  ) async {
    await openRound3(
      tester,
      essenSnack,
      vorrat: [vorratFood('Skyr', weight: '500 g', serving: 100)],
    );
    await typeAndCollect(tester, 'Skyr', 'Skyr');
    await tester.tap(find.bySemanticsLabel('Zurück').first);
    await settle(tester);
    await tester.tap(find.text('Weiter sammeln'));
    await settle(tester);
    expect(find.text('Gesammeltes verwerfen?'), findsNothing);
    expect(find.byKey(searchFieldKey), findsOneWidget);
    expect(barOf(1), findsWidgets);
  });
}
