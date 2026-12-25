// K60 (Look, round 3 of #940): in the diary list and in the bar, whole
// kilograms and litres read "kg" and "l"; everything else stays in g or ml.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

void main() {
  setUpAll(loadAppFonts);

  // (food word, brand, size, amount typed in the list, how it reads)
  final rows = <(String, String, String?, String, String)>[
    ('Reis', 'Uncle', null, '999', '999 g'),
    ('Reis', 'Uncle', null, '1000', '1 kg'),
    ('Reis', 'Uncle', null, '1250', '1250 g'),
    ('Reis', 'Uncle', null, '1500', '1500 g'),
    ('Reis', 'Uncle', null, '2000', '2 kg'),
    ('Saft', 'Milbona', '1 l', '1000', '1 l'),
    ('Saft', 'Milbona', '1 l', '2000', '2 l'),
  ];
  for (final (word, brand, size, typed, reads) in rows) {
    searchTest('K60: $typed ${size == null ? 'g' : 'ml'} of $word in Essen '
        'read "$reads" in the list and in the bar', (tester) async {
      await openRound3(
        tester,
        essenSnack,
        theme: AppTheme.light(),
        hits: [hit(word, brand: brand, size: size, nutrition: fullLabel(100))],
      );
      await typeAndCollect(tester, word, brand);
      await openList(tester, 1);
      await tester.tap(find.bySemanticsLabel('Menge $word ändern'));
      await settle(tester);
      await typeInSheet(tester, typed);
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);
      expect(find.text(reads), findsOneWidget, reason: 'the list');
      if (reads != '$typed ${size == null ? 'g' : 'ml'}') {
        expect(
          find.text('$typed ${size == null ? 'g' : 'ml'}'),
          findsNothing,
          reason: 'the list does not keep "$typed"',
        );
      }
      await backToSearchFromList(tester);
      expect(
        find.text(barText(brand, reads)),
        findsOneWidget,
        reason: 'the bar',
      );
    });
  }
}
