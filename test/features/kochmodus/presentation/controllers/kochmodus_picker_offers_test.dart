import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_picker_offers.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_picker_row.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

final _pots = CookPotsChosen(pots: const [cookPotA, cookPotB], inCans: false);

KochmodusView _view(
  CookRun run, {
  List<InventoryItem> items = const [],
  Map<String, int> others = const {},
}) => buildKochmodusView(
  run: run,
  saved: true,
  ended: false,
  busy: false,
  reopened: false,
  finished: null,
  tab: null,
  items: items,
  otherReservations: others,
  utensils: const [],
  parser: const TemplateIngredientParser(),
);

List<String> _ids(List<KochmodusOffer> offers) => [
  for (final offer in offers) offer.item.id,
];

void main() {
  final run = buildCookRun(pots: _pots, lines: [textLine('a', '300 g Reis')]);

  test('with a name match the other fitting items wait in rest', () {
    final view = _view(
      run,
      items: [
        stockItem('i1', 500).copyWith(name: 'Nudeln'),
        stockItem('i2', 500).copyWith(name: 'Reis'),
      ],
    );

    final offers = kochmodusPickerOffers(view, 'a', localeCode: 'de');

    expect(_ids(offers.matches), ['i2']);
    expect(_ids(offers.rest), ['i1']);
  });

  test('items in a unit that cannot supply the line go to rest', () {
    final view = _view(
      run,
      items: [
        stockItem('i1', 500).copyWith(name: 'Reis'),
        stockItem('i2', 5000, unit: InventoryAmountUnit.piece, scale: 1000),
        packItem('i3', 2),
      ],
    );

    final offers = kochmodusPickerOffers(view, 'a', localeCode: 'de');

    expect(_ids(offers.matches), ['i1']);
    expect(_ids(offers.rest), ['i2', 'i3']);
  });

  test('an item in the other of g and ml that fits by name is a match', () {
    final milk = buildCookRun(
      pots: _pots,
      lines: [textLine('a', '100 g Milch')],
    );
    final view = _view(
      milk,
      items: [
        stockItem(
          'i1',
          500,
          unit: InventoryAmountUnit.milliliter,
        ).copyWith(name: 'Milch'),
        stockItem('i2', 500).copyWith(name: 'Nudeln'),
      ],
    );

    final offers = kochmodusPickerOffers(view, 'a', localeCode: 'de');

    expect(_ids(offers.matches), ['i1']);
    expect(_ids(offers.rest), ['i2']);
  });

  test('a food that only fits by unit is no name match, the food of the '
      'name is', () {
    KochmodusPickerOffers offers(String text, List<InventoryItem> items) =>
        kochmodusPickerOffers(
          _view(
            buildCookRun(pots: _pots, lines: [textLine('a', text)]),
            items: items,
          ),
          'a',
          localeCode: 'de',
        );
    final flour = stockItem('flour', 500).copyWith(name: 'Mehl');
    final eggs = stockItem(
      'eggs',
      6000,
      unit: InventoryAmountUnit.piece,
      scale: 1000,
    ).copyWith(name: 'Eier');
    final milk = stockItem(
      'milk',
      1000,
      unit: InventoryAmountUnit.milliliter,
    ).copyWith(name: 'H-Milch');

    expect(_ids(offers('3 Eier', [flour, eggs]).matches), ['eggs']);
    expect(offers('3 Eier', [flour]).matches, isEmpty);
    expect(offers('Butter zum Braten', [milk, flour]).matches, isEmpty);
  });

  group('name matches stay on top without an amount to fit', () {
    KochmodusPickerOffers offers(String text, List<InventoryItem> items) =>
        kochmodusPickerOffers(
          _view(
            buildCookRun(pots: _pots, lines: [textLine('a', text)]),
            items: items,
          ),
          'a',
          localeCode: 'de',
        );

    final noodles = stockItem('noodles', 500).copyWith(name: 'Nudeln');
    final oil = stockItem(
      'oil',
      500,
      unit: InventoryAmountUnit.milliliter,
    ).copyWith(name: 'Rapsöl');

    test('a spoon keeps a food in g or ml on top', () {
      final found = offers('1 EL Öl', [noodles, oil]);

      expect(_ids(found.matches), ['oil']);
      expect(_ids(found.rest), ['noodles']);
    });

    test('a teaspoon keeps a food in g on top', () {
      final powder = stockItem('powder', 100).copyWith(name: 'Paprikapulver');

      expect(_ids(offers('1 TL Paprikapulver', [noodles, powder]).matches), [
        'powder',
      ]);
    });

    test('an unread amount keeps any food of its name on top', () {
      final pack = packItem('pack', 1).copyWith(name: 'Öl');

      expect(_ids(offers('etwas Öl', [noodles, oil, pack]).matches), [
        'pack',
        'oil',
      ]);
      expect(_ids(offers('1 Prise Salz', [noodles, pack]).matches), isEmpty);
    });

    test('pieces keep a food kept in grams on top', () {
      final onion = stockItem('onion', 500).copyWith(name: 'Zwiebeln');
      final found = offers('2 Zwiebeln', [noodles, onion]);

      expect(_ids(found.matches), ['onion']);
      expect(_ids(found.rest), ['noodles']);
    });

    test('a spoon keeps a food in whole packs and one in g, which a standard '
        'spoon fits, out of the matches: both wait in the rest', () {
      final mustard = packItem('mustard', 1).copyWith(name: 'Senf');
      final found = offers('1 EL Senf', [noodles, mustard]);

      expect(found.matches, isEmpty);
      expect(_ids(found.rest), ['noodles', 'mustard']);
    });

    test('a line in black pepper does not offer a black tea', () {
      final tea = stockItem('tea', 100).copyWith(name: 'Schwarzer Tee');
      final pepper = stockItem(
        'pepper',
        100,
      ).copyWith(name: 'Schwarzer Pfeffer');

      final found = offers('1/2 TL Schwarzer Pfeffer', [tea, pepper]);

      expect(_ids(found.matches), ['pepper']);
      expect(_ids(found.matches), isNot(contains('tea')));
    });

    test('a weak match stays off the top', () {
      final waffles = stockItem('waffles', 500).copyWith(name: 'Reiswaffeln');

      expect(offers('1 EL Reis', [waffles]).matches, isEmpty);
    });

    test('a food only inside another word stays off the top', () {
      final rice = stockItem('rice', 500).copyWith(name: 'Reis');
      final mince = stockItem('mince', 500).copyWith(name: 'Hackfleisch');
      final flakes = stockItem(
        'flakes',
        500,
      ).copyWith(name: 'Haferflocken', brand: 'Kölln');

      expect(offers('1 Ei', [rice, mince]).matches, isEmpty);
      expect(offers('2 Eier', [rice, mince]).matches, isEmpty);
      expect(offers('1 EL Öl', [flakes]).matches, isEmpty);
    });

    test('a food in a word that is another food stays off the top', () {
      final pork = stockItem('pork', 500).copyWith(name: 'Bio-Schweinefilet');

      expect(offers('1 EL Wein', [pork]).matches, isEmpty);
    });

    test('a short name before a part of the same food stays on top', () {
      final breast = stockItem(
        'breast',
        500,
      ).copyWith(name: 'Bio-Hähnchenbrust');

      expect(_ids(offers('2 Hähnchen', [breast]).matches), ['breast']);
    });

    test('a stronger and a weaker name both stay on top', () {
      final plain = stockItem('plain', 500).copyWith(name: 'Reis');
      final basmati = stockItem('basmati', 500).copyWith(name: 'Basmatireis');

      expect(_ids(offers('300 g Reis', [basmati, plain]).matches), [
        'plain',
        'basmati',
      ]);
    });
  });

  group('milk of several words and a line in pudding rice', () {
    final milk = stockItem(
      'milk',
      1000,
      unit: InventoryAmountUnit.milliliter,
    ).copyWith(name: 'Fettarme H-Milch');

    KochmodusPickerOffers offers(
      String lineText,
      List<InventoryItem> items, {
      Map<String, int> others = const {},
    }) => kochmodusPickerOffers(
      _view(
        buildCookRun(
          pots: _pots,
          lines: [
            textLine('milk', '1 l Milch'),
            textLine('rice', '250 g Milchreis'),
          ],
        ),
        items: items,
        others: others,
      ),
      lineText == 'milk' ? 'milk' : 'rice',
      localeCode: 'de',
    );

    test('the milk line takes it as a match', () {
      final found = offers('milk', [milk]);

      expect(_ids(found.matches), ['milk']);
    });

    test('the rice line offers it under all, not among the matches', () {
      final found = offers('rice', [milk]);

      expect(found.matches, isEmpty);
      expect(_ids(found.rest), ['milk']);
    });

    test('all of it held by another cooking leaves the rice line no match, so '
        'its hint is not the held one', () {
      final found = offers('rice', [milk], others: const {'milk': 1000});

      expect(found.matches, isEmpty);
    });

    test('"Vollmilch" is no name match of the pudding rice line', () {
      final whole = stockItem(
        'whole',
        1000,
        unit: InventoryAmountUnit.milliliter,
      ).copyWith(name: 'Vollmilch');

      final found = offers('rice', [whole]);

      expect(found.matches, isEmpty);
      expect(_ids(found.rest), ['whole']);
    });
  });

  group('the offers read the line as the page does', () {
    final onion = stockItem(
      'onion',
      4000,
      unit: InventoryAmountUnit.piece,
      scale: 1000,
    ).copyWith(name: 'Zwiebel');
    final salt = stockItem('salt', 500).copyWith(name: 'Salz');
    final beans = stockItem('beans', 500).copyWith(name: 'Bohnen');

    KochmodusPickerOffers offers(String text, {int portions = 4}) =>
        kochmodusPickerOffers(
          _view(
            buildCookRun(
              pots: _pots,
              portions: portions,
              lines: [textLine('a', text)],
            ),
            items: [onion, salt, beans],
          ),
          'a',
          localeCode: 'de',
        );

    test('a number word fits the item counted in pieces', () {
      expect(_ids(offers('eine Zwiebel').matches), ['onion']);
    });

    test('a part of a piece asks for that part', () {
      final found = offers('1 Zwiebel', portions: 1).matches.single;
      expect(found.needed, 250);
    });

    test('a half asks for half a piece', () {
      expect(offers('halbe Zwiebel').matches.single.needed, 500);
    });

    test('a pinch offers the food of its name', () {
      expect(_ids(offers('eine Prise Salz').matches), ['salt']);
      expect(_ids(offers('1 Prise Salz').matches), ['salt']);
    });
  });

  test('the pieces the cook typed keep asking for pieces without an item', () {
    final eggs = stockItem(
      'egg',
      6000,
      unit: InventoryAmountUnit.piece,
      scale: 1000,
    ).copyWith(name: 'Eier');
    final view = _view(
      buildCookRun(
        pots: _pots,
        lines: [
          textLine(
            'a',
            'Eier',
            amount: 3,
            amountUnit: TemplateIngredientUnit.piece,
            settlement: const LineShopping(),
          ),
        ],
      ),
      items: [
        eggs,
        stockItem('flour', 500).copyWith(name: 'Mehl'),
      ],
    );

    final offers = kochmodusPickerOffers(view, 'a', localeCode: 'de');

    expect(_ids(offers.matches), ['egg']);
    expect(_ids(offers.rest), ['flour']);
  });

  test('a word ahead of a size finds the food by its name', () {
    final view = _view(
      buildCookRun(
        pots: _pots,
        lines: [textLine('a', 'eine 400 g Dose Tomaten')],
      ),
      items: [
        stockItem('tin', 800).copyWith(name: 'Tomaten'),
        stockItem('flour', 500).copyWith(name: 'Mehl'),
      ],
    );

    final offers = kochmodusPickerOffers(view, 'a', localeCode: 'de');

    expect(_ids(offers.matches), ['tin']);
    expect(_ids(offers.rest), ['flour']);
  });

  test('a line that is gone has nothing to offer', () {
    final view = _view(run, items: [stockItem('i1', 500)]);

    final offers = kochmodusPickerOffers(view, 'nope', localeCode: 'de');

    expect(offers.matches, isEmpty);
    expect(offers.rest, isEmpty);
  });

  group('reservations of other runs', () {
    test('the picker offers what is free after other runs and own lines', () {
      final view = _view(
        buildCookRun(
          pots: _pots,
          lines: [
            textLine('a', '300 g Reis'),
            textLine('b', '100 g Reis', settlement: assigned({'i1': 100})),
          ],
        ),
        items: [stockItem('i1', 500), stockItem('i2', 200)],
        others: const {'i1': 150},
      );

      final offers = kochmodusOffers(view, 'a');
      final first = offers.singleWhere((offer) => offer.item.id == 'i1');
      final second = offers.singleWhere((offer) => offer.item.id == 'i2');

      expect(first.reserved, 250);
      expect(first.available, 250);
      expect(first.needed, 300);
      expect(first.missing, 50);
      expect(second.reserved, 0);
      expect(second.available, 200);
      expect(second.missing, 100);
      expect(view.otherReservations, {'i1': 150});
    });

    test('the own take of the line does not count against it', () {
      final view = _view(
        buildCookRun(
          pots: _pots,
          lines: [
            textLine('a', '300 g Reis', settlement: assigned({'i1': 300})),
          ],
        ),
        items: [stockItem('i1', 500)],
        others: const {'i1': 100},
      );

      final offer = kochmodusOffers(view, 'a').single;

      expect(offer.reserved, 100);
      expect(offer.available, 400);
      expect(offer.missing, 0);
    });

    test('the picker skips used up items except those the line takes', () {
      final view = _view(
        buildCookRun(
          pots: _pots,
          lines: [
            textLine('a', '300 g Reis', settlement: assigned({'i1': 0})),
          ],
        ),
        items: [
          stockItem('i1', 0, initial: 500),
          stockItem('i2', 0, initial: 500),
          stockItem('i3', 50),
        ],
      );

      expect(
        kochmodusOffers(view, 'a').map((offer) => offer.item.id),
        unorderedEquals(['i1', 'i3']),
      );
    });

    test('a line that is gone has no offers', () {
      final view = _view(buildCookRun(), items: [stockItem('i1', 500)]);

      expect(kochmodusOffers(view, 'nope'), isEmpty);
    });
  });
}
