// K62 (A1, round 4 of #940, user decision "A" 2026-12-24): with a typed
// amount the rows show the values for that amount, the line above the group
// says "für 200 g" or "je 100 g/ml". Since Zeile K2 (2026-12-24) the kcal
// stand in the bar below the picture, the stock text at the right end of the
// first line, and the typed amount (or what the plus takes) at the right end
// of the second line. One test per row of the criteria's table "The rows,
// A1", and the rows of the table "What is searched and what the plus takes".
// K40: how the screen reader reads a converted row, once, as one text.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// What a case puts into the page.
class _Setup {
  const new({
    this.vorrat = const [],
    this.generics = const [],
    this.hits = const [],
  });

  final List<InventoryItem> vorrat;
  final List<Map<String, Object?>> generics;
  final List<OffProductSearchResult> hits;
}

class _Case {
  const new(
    this.title,
    this.way,
    this.typed,
    this.setup, {
    required this.rows,
    this.card,
    this.brand,
  });

  final String title;
  final String way;
  final String typed;
  final Future<_Setup> Function() setup;
  final String? card;
  final String? brand;
  final List<RowShows> rows;
}

InventoryItem _ownSkyr({int left = 300, int initial = 500}) => vorratFood(
  'Skyr',
  brand: 'Milbona',
  left: left,
  initial: initial,
  nutrition: label(kcal: 63, fat: 0.2, carbs: 4, protein: 11),
);

final OffProductSearchResult _vergro = foodHit(
  'Apfel',
  brand: 'Vergro',
  nutrition: label(kcal: 52, fat: 0.5, carbs: 11.2, protein: 0.5),
);
final OffProductSearchResult _trimm = foodHit(
  'Apfel',
  brand: 'Trimm',
  nutrition: label(kcal: 43, fat: 0.1, carbs: 10.2, protein: 0.1),
);
final OffProductSearchResult _gala = foodHit(
  'Apfel',
  brand: 'Gala Bio Demeter',
  nutrition: label(kcal: 54, fat: 0.2, carbs: 12.5, protein: 0.3),
);
final OffProductSearchResult _edeka = foodHit(
  'Apfelsaft',
  brand: 'Edeka',
  per100Ml: true,
  nutrition: label(kcal: 39, fat: 0.1, carbs: 9, protein: 0.1),
);
final OffProductSearchResult _weihenstephan = foodHit(
  'Milch',
  brand: 'Weihenstephan',
  per100Ml: true,
  nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
);
final OffProductSearchResult _milchbroetchen = foodHit(
  'Milchbrötchen',
  nutrition: label(kcal: 330, fat: 9, carbs: 52, protein: 9),
);

const _apfel = RowShows(
  'Apfel',
  ['Apfel'],
  exact: true,
  kcal: '116',
  fat: '1',
  carbs: '23,4',
  protein: '0,8',
  stock: '',
  end: '200 g',
);

final List<_Case> _cases = [
  _Case(
    'K62-1',
    'Essen',
    '200g apfel',
    () async =>
        _Setup(generics: [fixtureApfel], hits: [_vergro, _trimm, _gala]),
    card: 'für 200 g',
    brand: 'für 200 g',
    rows: const [
      _apfel,
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '104',
        fat: '1',
        carbs: '22,4',
        protein: '1',
        stock: '',
        end: '200 g',
      ),
      RowShows(
        'Trimm',
        ['Apfel', 'Trimm'],
        kcal: '86',
        fat: '0,2',
        carbs: '20,4',
        protein: '0,2',
        stock: '',
        end: '200 g',
      ),
      RowShows(
        'Gala',
        ['Apfel', 'Gala Bio Demeter'],
        kcal: '108',
        fat: '0,4',
        carbs: '25',
        protein: '0,6',
        stock: '',
        end: '200 g',
      ),
    ],
  ),
  _Case(
    'K62-2 own pack from the generic Apfel, 3 Stück at 125 g',
    'Essen',
    '200g apfel',
    () async => _Setup(
      vorrat: [
        await stockedGeneric(
          fixtureApfel,
          name: 'Apfel',
          amount: const GenericFoodPieces(3, 125),
        ),
      ],
      generics: [fixtureApfel],
      hits: [_vergro],
    ),
    card: 'für 200 g',
    brand: 'für 200 g',
    rows: const [
      RowShows(
        'Apfel',
        ['Apfel'],
        exact: true,
        kcal: '116',
        fat: '1',
        carbs: '23,4',
        protein: '0,8',
        stock: '3 Stück da',
        end: '200 g',
      ),
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '104',
        fat: '1',
        carbs: '22,4',
        protein: '1',
        stock: '',
        end: '200 g',
      ),
    ],
  ),
  _Case(
    'K62-2b own pack from the generic Apfel, 1 Stück at 125 g: the plus takes '
        'less than typed, the right end says what it takes (P1)',
    'Essen',
    '200g apfel',
    () async => _Setup(
      vorrat: [
        await stockedGeneric(
          fixtureApfel,
          name: 'Apfel',
          amount: const GenericFoodPieces(1, 125),
        ),
      ],
      generics: [fixtureApfel],
      hits: [_vergro],
    ),
    card: 'für 200 g',
    brand: 'für 200 g',
    rows: const [
      RowShows(
        'Apfel',
        ['Apfel'],
        exact: true,
        kcal: '116',
        fat: '1',
        carbs: '23,4',
        protein: '0,8',
        stock: '1 Stück da',
        end: '1 Stück',
      ),
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '104',
        fat: '1',
        carbs: '22,4',
        protein: '1',
        stock: '',
        end: '200 g',
      ),
    ],
  ),
  _Case(
    'K62-2c own pack from the generic Apfel, 3 Stück at 125 g, 400 g typed: '
        'the plus takes 3 Stück (P1)',
    'Essen',
    '400g apfel',
    () async => _Setup(
      vorrat: [
        await stockedGeneric(
          fixtureApfel,
          name: 'Apfel',
          amount: const GenericFoodPieces(3, 125),
        ),
      ],
      generics: [fixtureApfel],
    ),
    card: 'für 400 g',
    rows: const [
      RowShows(
        'Apfel',
        ['Apfel'],
        exact: true,
        kcal: '232',
        fat: '2',
        carbs: '46,8',
        protein: '1,6',
        stock: '3 Stück da',
        end: '3 Stück',
      ),
    ],
  ),
  _Case(
    'K62-3 own pack Brötchen, no piece weight',
    'Essen',
    '200 g brötchen',
    () async => _Setup(
      vorrat: [
        vorratFood(
          'Brötchen',
          left: 4,
          unit: InventoryAmountUnit.piece,
          nutrition: label(kcal: 270, fat: 2, carbs: 52, protein: 9),
        ),
      ],
    ),
    card: 'für 200 g',
    rows: const [
      RowShows(
        'Brötchen',
        ['Brötchen'],
        kcal: '540',
        fat: '4',
        carbs: '104',
        protein: '18',
        stock: '4 Stück da',
        end: '200 g',
      ),
    ],
  ),
  _Case(
    'K62-4 own pack Skyr, 100 g da: the plus takes 100 g, the right end says '
        'it (P1)',
    'Essen',
    'skyr 200 g',
    () async => _Setup(vorrat: [_ownSkyr(left: 100)]),
    card: 'für 200 g',
    rows: const [
      RowShows(
        'Milbona',
        ['Skyr', 'Milbona'],
        kcal: '126',
        fat: '0,4',
        carbs: '8',
        protein: '22',
        stock: '100 g da',
        end: '100 g',
      ),
    ],
  ),
  _Case(
    'K62-4b own pack "Skyr" without a brand, 100 g da (P1)',
    'Essen',
    'skyr 200 g',
    () async => _Setup(
      vorrat: [
        vorratFood(
          'Skyr',
          left: 100,
          initial: 500,
          nutrition: label(kcal: 63, fat: 0.2, carbs: 4, protein: 11),
        ),
      ],
    ),
    card: 'für 200 g',
    rows: const [
      RowShows(
        'Skyr',
        ['Skyr'],
        exact: true,
        kcal: '126',
        fat: '0,4',
        carbs: '8',
        protein: '22',
        stock: '100 g da',
        end: '100 g',
      ),
    ],
  ),
  _Case(
    'K62-4c brand hit "Skyr" whose barcode lies in the Vorrat with 100 g left '
        '(S37): the plus takes 100 g (P1)',
    'Essen',
    'skyr 200 g',
    () async => _Setup(
      vorrat: [
        vorratFood(
          'Quark',
          left: 100,
          initial: 500,
          barcode: '4000000000099',
          nutrition: label(kcal: 63, fat: 0.2, carbs: 4, protein: 11),
        ),
      ],
      hits: [
        foodHit(
          'Skyr',
          brand: 'Milbona',
          code: '4000000000099',
          size: '500 g',
          nutrition: label(kcal: 63, fat: 0.2, carbs: 4, protein: 11),
        ),
      ],
    ),
    brand: 'für 200 g',
    rows: const [
      RowShows(
        'Milbona',
        ['Skyr', 'Milbona'],
        kcal: '126',
        fat: '0,4',
        carbs: '8',
        protein: '22',
        end: '100 g',
      ),
    ],
  ),
  _Case(
    'K62-5 a brand drink per 100 ml among brands per 100 g',
    'Essen',
    '200g apfel',
    () async => _Setup(generics: [fixtureApfel], hits: [_vergro, _edeka]),
    card: 'für 200 g',
    brand: 'für 200 g',
    rows: const [
      _apfel,
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '104',
        fat: '1',
        carbs: '22,4',
        protein: '1',
        stock: '',
        end: '200 g',
      ),
      RowShows(
        'Edeka',
        ['Apfelsaft', 'Edeka'],
        kcal: '39',
        fat: '0,1',
        carbs: '9',
        protein: '0,1',
        stock: '',
        end: 'je 100 ml',
      ),
    ],
  ),
  _Case(
    'K62-6 400 ml: an own pack and a generic Milch fit, no brand does',
    'Essen',
    'milch 400ml',
    () async => _Setup(
      vorrat: [
        vorratFood(
          'Milch',
          brand: 'Weihenstephan',
          left: 231,
          initial: 1000,
          unit: InventoryAmountUnit.milliliter,
          nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
        ),
      ],
      generics: [fixtureMilch],
      hits: [_milchbroetchen],
    ),
    card: 'für 400 ml',
    brand: 'je 100 g/ml',
    rows: const [
      RowShows(
        'Weihenstephan',
        ['Milch', 'Weihenstephan'],
        kcal: '256',
        fat: '14',
        carbs: '19,2',
        protein: '13,6',
        stock: '231 ml da',
        end: '231 ml',
      ),
      RowShows(
        'Milch',
        ['Milch'],
        exact: true,
        kcal: '248',
        fat: '14',
        carbs: '19,2',
        protein: '13,2',
        stock: '',
        end: '400 ml',
      ),
      RowShows(
        'Milchbrötchen',
        ['Milchbrötchen'],
        kcal: '330',
        fat: '9',
        carbs: '52',
        protein: '9',
        stock: '',
        end: '100 g',
      ),
    ],
  ),
  _Case(
    'K62-7 400 ml: a brand drink fits, a brand roll per 100 g does not',
    'Essen',
    'milch 400ml',
    () async => _Setup(
      generics: [fixtureMilch],
      hits: [_weihenstephan, _milchbroetchen],
    ),
    card: 'für 400 ml',
    brand: 'für 400 ml',
    rows: const [
      RowShows(
        'Milch',
        ['Milch'],
        exact: true,
        kcal: '248',
        fat: '14',
        carbs: '19,2',
        protein: '13,2',
        stock: '',
        end: '400 ml',
      ),
      RowShows(
        'Weihenstephan',
        ['Milch', 'Weihenstephan'],
        kcal: '256',
        fat: '14',
        carbs: '19,2',
        protein: '13,6',
        stock: '',
        end: '400 ml',
      ),
      RowShows(
        'Milchbrötchen',
        ['Milchbrötchen'],
        kcal: '330',
        fat: '9',
        carbs: '52',
        protein: '9',
        stock: '',
        end: 'je 100 g',
      ),
    ],
  ),
  _Case(
    'K62-8 the unit does not fit anything: per 100 and "je 100 g/ml"',
    'Essen',
    'apfel 200 ml',
    () async => _Setup(generics: [fixtureApfel], hits: [_vergro, _trimm]),
    card: 'je 100 g/ml',
    brand: 'je 100 g/ml',
    rows: const [
      RowShows(
        'Apfel',
        ['Apfel'],
        exact: true,
        kcal: '58',
        fat: '0,5',
        carbs: '11,7',
        protein: '0,4',
        stock: '',
        end: '90 g',
      ),
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '52',
        fat: '0,5',
        carbs: '11,2',
        protein: '0,5',
        stock: '',
        end: '100 g',
      ),
      RowShows(
        'Trimm',
        ['Apfel', 'Trimm'],
        kcal: '43',
        fat: '0,1',
        carbs: '10,2',
        protein: '0,1',
        stock: '',
        end: '100 g',
      ),
    ],
  ),
  _Case(
    'K62-9 ml typed: the card does not fit, a brand drink does',
    'Essen',
    'apfel 200 ml',
    () async => _Setup(generics: [fixtureApfel], hits: [_vergro, _edeka]),
    card: 'je 100 g/ml',
    brand: 'für 200 ml',
    rows: const [
      RowShows(
        'Apfel',
        ['Apfel'],
        exact: true,
        kcal: '58',
        fat: '0,5',
        carbs: '11,7',
        protein: '0,4',
        stock: '',
        end: '90 g',
      ),
      RowShows(
        'Edeka',
        ['Apfelsaft', 'Edeka'],
        kcal: '78',
        fat: '0,2',
        carbs: '18',
        protein: '0,2',
        stock: '',
        end: '200 ml',
      ),
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '52',
        fat: '0,5',
        carbs: '11,2',
        protein: '0,5',
        stock: '',
        end: 'je 100 g',
      ),
    ],
  ),
  _Case(
    'K62-10 a hit with a missing value keeps "Nährwerte fehlen" and the pencil',
    'Essen',
    '200g apfel',
    () async => _Setup(
      generics: [fixtureApfel],
      hits: [
        foodHit(
          'Apfelchips',
          nutrition: label(kcal: 42, carbs: 80, protein: 2),
        ),
      ],
    ),
    card: 'für 200 g',
    brand: 'für 200 g',
    rows: const [
      _apfel,
      RowShows(
        'Apfelchips',
        ['Apfelchips', 'Nährwerte fehlen'],
        kcal: '84',
        stock: '',
        end: '',
        pencil: true,
      ),
    ],
  ),
  _Case(
    'K62-11 0,4 g: all values round to 0, an empty card has no line',
    'Essen',
    '0,4 g salz',
    () async => _Setup(
      hits: [
        foodHit(
          'Kräutersalz',
          nutrition: label(kcal: 25, fat: 0.5, carbs: 4, protein: 1),
        ),
      ],
    ),
    brand: 'für 0,4 g',
    rows: const [
      RowShows(
        'Kräutersalz',
        ['Kräutersalz'],
        kcal: '0',
        fat: '0',
        carbs: '0',
        protein: '0',
        stock: '',
        end: '0,4 g',
      ),
    ],
  ),
  _Case(
    'K62-12 2 kg: big values with the thousands dot',
    'Essen',
    '2 kg apfel',
    () async => _Setup(generics: [fixtureApfel], hits: [_vergro]),
    card: 'für 2 kg',
    brand: 'für 2 kg',
    rows: const [
      RowShows(
        'Apfel',
        ['Apfel'],
        exact: true,
        kcal: '1.160',
        fat: '10',
        carbs: '234',
        protein: '8',
        stock: '',
        end: '2 kg',
      ),
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '1.040',
        fat: '10',
        carbs: '224',
        protein: '10',
        stock: '',
        end: '2 kg',
      ),
    ],
  ),
  _Case(
    'K62-13 Vorrat 500 g: the generic Apfel that also lies in the Vorrat '
        'is converted, the brand is per 100',
    'Vorrat',
    'apfel 500 g',
    () async => _Setup(
      vorrat: [
        await stockedGeneric(
          fixtureApfel,
          name: 'Apfel',
          amount: const GenericFoodPieces(3, 125),
        ),
      ],
      generics: [fixtureApfel],
      hits: [
        foodHit(
          'Apfel',
          brand: 'Vergro',
          size: '1 kg',
          nutrition: label(kcal: 52, fat: 0.5, carbs: 11.2, protein: 0.5),
        ),
      ],
    ),
    card: 'für 500 g',
    brand: 'je 100 g/ml',
    rows: const [
      RowShows(
        'Apfel',
        ['Apfel'],
        exact: true,
        kcal: '290',
        fat: '2,5',
        carbs: '58,5',
        protein: '2',
        stock: '3 Stück da',
        end: '500 g',
      ),
      RowShows(
        'Vergro',
        ['Apfel', 'Vergro'],
        kcal: '52',
        fat: '0,5',
        carbs: '11,2',
        protein: '0,5',
        stock: '',
        end: '1 kg',
      ),
    ],
  ),
  _Case(
    'K62-14 Vorrat 200 g: no generic Skyr, nothing fits, all per 100',
    'Vorrat',
    'skyr 200 g',
    () async => _Setup(
      vorrat: [
        vorratFood(
          'Skyr',
          brand: 'Milbona',
          left: 300,
          initial: 500,
          weight: '500 g',
          nutrition: label(kcal: 63, fat: 0.2, carbs: 4, protein: 11),
        ),
      ],
      hits: [
        foodHit(
          'Skyr',
          brand: 'Ehrmann',
          size: '450 g',
          nutrition: label(kcal: 62, fat: 0.2, carbs: 4, protein: 10),
        ),
      ],
    ),
    card: 'je 100 g/ml',
    brand: 'je 100 g/ml',
    rows: const [
      RowShows(
        'Milbona',
        ['Skyr', 'Milbona'],
        kcal: '63',
        fat: '0,2',
        carbs: '4',
        protein: '11',
        stock: '300 g da',
        end: '500 g',
      ),
      RowShows(
        'Ehrmann',
        ['Skyr', 'Ehrmann'],
        kcal: '62',
        fat: '0,2',
        carbs: '4',
        protein: '10',
        stock: '',
        end: '450 g',
      ),
    ],
  ),
  _Case(
    'K62-15 Vorrat 200 g: a generic Skyr is converted, the own pack is not',
    'Vorrat',
    'skyr 200 g',
    () async => _Setup(
      vorrat: [
        vorratFood(
          'Skyr',
          brand: 'Milbona',
          left: 300,
          initial: 500,
          weight: '500 g',
          nutrition: label(kcal: 63, fat: 0.2, carbs: 4, protein: 11),
        ),
      ],
      generics: [fixtureSkyr],
      hits: [
        foodHit(
          'Skyr',
          brand: 'Ehrmann',
          size: '450 g',
          nutrition: label(kcal: 62, fat: 0.2, carbs: 4, protein: 10),
        ),
      ],
    ),
    card: 'für 200 g',
    brand: 'je 100 g/ml',
    rows: const [
      RowShows(
        'Skyr',
        ['Skyr'],
        exact: true,
        kcal: '126',
        fat: '0,4',
        carbs: '8',
        protein: '22',
        stock: '',
        end: '200 g',
      ),
      RowShows(
        'Milbona',
        ['Skyr', 'Milbona'],
        kcal: '126',
        fat: '0,4',
        carbs: '8',
        protein: '22',
        stock: '300 g da',
        end: '200 g',
      ),
    ],
  ),
  _Case(
    'what-is-searched: "milch 1,5 l" reads 1500 ml',
    'Essen',
    'milch 1,5 l',
    () async => _Setup(generics: [fixtureMilch]),
    card: 'für 1500 ml',
    rows: const [
      RowShows(
        'Milch',
        ['Milch'],
        exact: true,
        kcal: '930',
        fat: '52,5',
        carbs: '72',
        protein: '49,5',
        stock: '',
        end: '1500 ml',
      ),
    ],
  ),
  _Case(
    'what-is-searched: Vorrat "mehl 1kg"',
    'Vorrat',
    'mehl 1kg',
    () async => _Setup(generics: [fixtureMehl]),
    card: 'für 1 kg',
    rows: const [
      RowShows(
        'Mehl',
        ['Mehl'],
        exact: true,
        kcal: '3.480',
        fat: '10',
        carbs: '720',
        protein: '100',
        stock: '',
        end: '1 kg',
      ),
    ],
  ),
  _Case(
    'what-is-searched: "nüsse 12,5 g" with a hit Walnüsse, exactly',
    'Essen',
    'nüsse 12,5 g',
    () async => _Setup(
      hits: [
        foodHit(
          'Walnüsse',
          brand: 'Bio',
          nutrition: label(kcal: 600, fat: 60, carbs: 12, protein: 16),
        ),
      ],
    ),
    brand: 'für 12,5 g',
    rows: const [
      RowShows(
        'Walnüsse',
        ['Walnüsse', 'Bio'],
        kcal: '75',
        fat: '7,5',
        carbs: '1,5',
        protein: '2',
        stock: '',
        end: '12,5 g',
      ),
    ],
  ),
  _Case(
    'what-is-searched: "skyr 200 g", an opened pack with 100 g and a closed '
        'one with 500 g make one row with 600 g da',
    'Essen',
    'skyr 200 g',
    () async => _Setup(vorrat: [_ownSkyr(left: 100), _ownSkyr(left: 500)]),
    card: 'für 200 g',
    rows: const [
      RowShows(
        'Milbona',
        ['Skyr', 'Milbona'],
        kcal: '126',
        fat: '0,4',
        carbs: '8',
        protein: '22',
        stock: '600 g da',
        end: '200 g',
      ),
    ],
  ),
];

Future<void> _open(WidgetTester tester, _Case c) async {
  final setup = await c.setup();
  final off = await serverWith(
    eaten: setup.generics,
    raw: setup.generics,
    hits: setup.hits,
  );
  final args = c.way == 'Essen' ? essen : ways['Vorrat']!;
  await openCollecting(tester, args, off: off, vorrat: setup.vorrat);
  await typeSearch(tester, c.typed);
}

void main() {
  for (final c in _cases) {
    searchTest('K62 (A1): ${c.way}, "${c.typed}": ${c.title}', (tester) async {
      await _open(tester, c);

      expectRows(tester, c.rows);
      expectLines(tester, card: c.card, brand: c.brand);
    });
  }

  for (final way in ['Beleg', 'Kombinieren']) {
    searchTest('K62 (A1): $way, "200g apfel": no line "für …", the rows '
        'show per 100 as today', (tester) async {
      final off = await serverWith(eaten: [fixtureApfel], hits: [_vergro]);
      await openCollecting(
        tester,
        way == 'Beleg' ? beleg('HAFERFL ZART 500G') : ways[way]!,
        off: off,
      );
      await typeSearch(tester, '200g apfel');

      expect(
        groupLines(tester).where((l) => l.text.startsWith('für ')),
        isEmpty,
      );
      expect(
        rowText(tester, rowWith('Vergro')),
        contains('52 kcal'),
        reason: 'per 100, not converted',
      );
    });
  }

  group('K40: how the screen reader reads a converted row', () {
    for (final (title, id, label) in [
      (
        'K62-1',
        'Apfel',
        '116 kcal, Fett 1, Kohlenhydrate 23,4, Eiweiß 0,8, für 200 g',
      ),
      (
        'K62-4b',
        'Skyr',
        'Skyr, 126 kcal, Fett 0,4, Kohlenhydrate 8, Eiweiß 22, für 200 g, '
            '100 g, 100 g da',
      ),
      (
        'K62-5',
        'Apfelsaft Edeka',
        '39 kcal, Fett 0,1, Kohlenhydrate 9, Eiweiß 0,1, je 100 ml',
      ),
      (
        'K62-12',
        'Apfel',
        '1.160 kcal, Fett 10, Kohlenhydrate 234, Eiweiß 8, für 2 kg',
      ),
    ]) {
      searchTest('K40: the kcal of "$id" are read "$label"', (tester) async {
        final c = _cases.firstWhere((c) => c.title.startsWith(title));
        await _open(tester, c);

        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(label))),
          findsWidgets,
          reason: 'a node that reads "$label"',
        );
        expect(
          find.bySemanticsLabel(RegExp('^${RegExp.escape(id)}.* dazunehmen\$')),
          findsWidgets,
          reason: 'the plus label stays "<row> dazunehmen"',
        );
      });
    }
  });
}
