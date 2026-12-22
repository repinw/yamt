import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'collect_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

// The device is offline; the fakes take a write in and complete at once, as
// the real repositories do (commitBatchInBackground). "The server never
// answers" is Phone only.

List<String> _names(Iterable<String> names) => names.toList()..sort();

void main() {
  final foods = <String, (String, String, double)>{
    'Apfel': ('Apfel', 'Vergro', 58),
    'Reis': ('Reis', 'Uncle', 117),
    'Brot': ('Brot', 'Lieken', 207),
  };

  for (final count in [3, 1]) {
    final wanted = foods.values.take(count).toList();
    searchTest('K32: offline, "Ins Tagebuch" enters $count food(s) and the '
        'search closes', (tester) async {
      final diary = FlakyDiary();
      await openCollecting(
        tester,
        essen,
        diaryOverride: diary,
        offline: true,
        hits: [
          for (final (name, brand, kcal) in wanted)
            hit(name, brand: brand, nutrition: fullLabel(kcal)),
        ],
      );
      for (final (name, brand, _) in wanted) {
        await typeSearch(tester, name);
        await collect(tester, brand);
      }
      await tester.tap(find.text('Ins Tagebuch'));
      await settle(tester);

      expect(
        _names(diary.entries.map((entry) => entry.name)),
        [for (final (name, _, _) in wanted) name]..sort(),
      );
      expect(find.byKey(searchFieldKey), findsNothing, reason: 'closed');
      expect(find.byKey(openPageButtonKey), findsOneWidget);
      expect(find.byType(AppSnackBarView), findsNothing);
    });
  }

  searchTest('K32: offline, "In den Vorrat" enters both foods and the '
      'search closes', (tester) async {
    final vorrat = FlakyVorrat(const <InventoryItem>[]);
    await openCollecting(
      tester,
      ways['Vorrat']!,
      vorratOverride: vorrat,
      offline: true,
      hits: [
        hit('Skyr', brand: 'Milbona', size: '500 g', nutrition: fullLabel(63)),
        hit(
          'Haferflocken',
          brand: 'Kölln',
          size: '500 g',
          nutrition: fullLabel(372),
        ),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');
    await typeSearch(tester, 'Haferflocken');
    await collect(tester, 'Kölln');
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    expect(_names(vorrat.items.map((item) => item.name)), [
      'Haferflocken',
      'Skyr',
    ]);
    expect(find.byKey(searchFieldKey), findsNothing, reason: 'closed');
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });
}
