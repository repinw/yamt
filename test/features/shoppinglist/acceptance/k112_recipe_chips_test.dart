// Source: K112 of lib/features/shoppinglist/CRITERIA.md (issue #1068): the
// recipe chips filter the list on both states. Not tested: the color dot on a
// tile (look).
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';

DateTime _at(int n) => acceptanceNow.subtract(Duration(hours: 100 - n));

Finder _chip(String recipe) => keyed('shopping_list_recipe_chip_$recipe');

Finder get _all => keyed('shopping_list_recipe_chip_all');

List<Map<String, dynamic>> _stored() => [
  storedEntry('Hackfleisch', recipes: ['Lasagne'], addedAt: _at(1)),
  storedEntry('Lasagneplatten', recipes: ['Lasagne'], addedAt: _at(2)),
  storedEntry('Kidneybohnen', recipes: ['Chili con Carne'], addedAt: _at(3)),
  storedEntry('Zahnpasta', addedAt: _at(4)),
];

void main() {
  setUpAll(loadAppFonts);

  for (final shop in [false, true]) {
    final side = shop ? 'Im Laden' : 'Zuhause';

    testWidgets('K112: $side shows the chips "Alles", "Lasagne", "Chili con '
        'Carne", all entries, and no count on a chip', (tester) async {
      await pumpListPage(tester, stored: _stored());
      if (shop) await showShop(tester);

      expect(paragraphTexts(tester, _all), ['Alles']);
      expect(paragraphTexts(tester, _chip('Lasagne')), ['Lasagne']);
      expect(paragraphTexts(tester, _chip('Chili con Carne')), [
        'Chili con Carne',
      ]);
      final lefts = [
        for (final chip in [_all, _chip('Lasagne'), _chip('Chili con Carne')])
          tester.getTopLeft(chip),
      ];
      expect(
        lefts.map((offset) => offset.dy.round()).toSet().length,
        1,
        reason: 'one row of chips',
      );
      expect(lefts[0].dx, lessThan(lefts[1].dx));
      expect(lefts[1].dx, lessThan(lefts[2].dx));
      final names = shop ? shopNames(tester) : homeNames(tester);
      expect(names, [
        'Hackfleisch',
        'Lasagneplatten',
        'Kidneybohnen',
        'Zahnpasta',
      ]);
    });

    testWidgets('K112: $side: "Lasagne" shows only its two entries, the '
        'title still reads "4 offen"', (tester) async {
      await pumpListPage(tester, stored: _stored());
      if (shop) await showShop(tester);

      await tapAndSettle(tester, _chip('Lasagne'));

      final names = shop ? shopNames(tester) : homeNames(tester);
      expect(names, ['Hackfleisch', 'Lasagneplatten']);
      expect(titleCount(tester), '4 offen');

      await tapAndSettle(tester, _all);
      final all = shop ? shopNames(tester) : homeNames(tester);
      expect(all, hasLength(4));
    });
  }

  testWidgets('K112: adding "Zahnbürste" in the tray picks "Alles" again', (
    tester,
  ) async {
    await pumpListPage(tester, stored: _stored());
    await tapAndSettle(tester, _chip('Lasagne'));

    await addInTray(tester, 'Zahnbürste');

    expect(homeNames(tester), contains('Zahnbürste'));
    expect(homeNames(tester), hasLength(5));
  });

  testWidgets('K112: ticking the last entries of the picked recipe removes '
      'its chip and picks "Alles"', (tester) async {
    await pumpListPage(tester, stored: _stored());
    await showShop(tester);
    await tapAndSettle(tester, _chip('Lasagne'));

    await tickOff(tester, 'Hackfleisch');
    await tickOff(tester, 'Lasagneplatten');

    expect(_chip('Lasagne'), findsNothing);
    expect(_all, findsOneWidget);
    expect(shopNames(tester), ['Kidneybohnen', 'Zahnpasta']);
  });

  testWidgets('K112: no open entry belongs to a recipe: no chips, not even '
      '"Alles"', (tester) async {
    await pumpListPage(
      tester,
      stored: [
        storedEntry('Zahnpasta', addedAt: _at(1)),
        storedEntry(
          'Hackfleisch',
          recipes: ['Lasagne'],
          isDone: true,
          doneAt: _at(2),
        ),
      ],
    );

    expect(_all, findsNothing);
    expect(_chip('Lasagne'), findsNothing);
    await showShop(tester);
    expect(_all, findsNothing);
  });

  testWidgets('K112: an entry for two recipes shows under both chips', (
    tester,
  ) async {
    await pumpListPage(
      tester,
      stored: [
        storedEntry(
          'Zwiebeln',
          recipes: ['Lasagne', 'Chili con Carne'],
          addedAt: _at(1),
        ),
        storedEntry('Zahnpasta', addedAt: _at(2)),
      ],
    );

    await tapAndSettle(tester, _chip('Lasagne'));
    expect(homeNames(tester), ['Zwiebeln']);
    await tapAndSettle(tester, _chip('Chili con Carne'));
    expect(homeNames(tester), ['Zwiebeln']);
  });
}
