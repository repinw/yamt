import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_held_support.dart';
import 'vorbereiten_harness.dart';

// P10: on "Alles bereit" the second line of a picked row names the free stock
// in the unit of the recipe line.

const _oneHundred = CookLineConversion(
  amountPerPiece: 100,
  unit: TemplateIngredientUnit.gram,
);

InventoryItem _food(
  String name,
  int amount, {
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
}) => stockItem('x', amount, unit: unit).copyWith(name: name);

Future<Vorbereiten> _open(
  WidgetTester tester,
  String text,
  int take,
  InventoryItem item, {
  CookLineConversion? conversion,
  List<String> mustNot = const [],
}) async {
  final v = await Vorbereiten.open(
    tester,
    run: vorbereitenRun([
      pickedLine('l', text, 'x', take, conversion: conversion),
    ]),
    stock: [item],
  );
  for (final word in mustNot) {
    expect(v.textsOf(v.row('l')), isNot(contains(word)));
  }
  return v;
}

void main() {
  final rows =
      <(String, String, int, InventoryItem, CookLineConversion?, String)>[
        (
          '200 g Möhren',
          '200 g Möhren',
          200,
          _food('Möhren', 1000),
          null,
          'von 1.000 g',
        ),
        ('10 g Öl', '10 g Öl', 10, _food('Öl', 670), null, 'von 670 g'),
        (
          '10 g Öl, kept in ml',
          '10 g Öl',
          10,
          _food('Öl', 732, unit: InventoryAmountUnit.milliliter),
          null,
          'von 732 g',
        ),
        (
          '40 ml Sojasoße, kept in g',
          '40 ml Sojasoße',
          40,
          _food('Sojasoße', 188),
          null,
          'von 188 ml',
        ),
        (
          '1 Zwiebel, kept in g',
          '1 Zwiebel',
          100,
          _food('Zwiebel', 1000),
          _oneHundred,
          'etwa 100 g von 1.000 g',
        ),
        (
          '2 Zwiebel, kept in g',
          '2 Zwiebel',
          200,
          _food('Zwiebel', 1000),
          _oneHundred,
          'etwa 200 g von 1.000 g',
        ),
        (
          '1 Zwiebel, kept in pieces',
          '1 Zwiebel',
          1,
          _food('Zwiebeln', 5, unit: InventoryAmountUnit.piece),
          null,
          'von 5 Stück',
        ),
        (
          '200 g Möhren, kept in pieces',
          '200 g Möhren',
          1,
          _food('Möhren', 6, unit: InventoryAmountUnit.piece),
          null,
          'von 6 Stück',
        ),
        (
          '2 TL Paprikapulver, 1 TL = 3 g',
          '2 TL Paprikapulver',
          6,
          _food('Paprikapulver', 50),
          const CookLineConversion(
            amountPerPiece: 3,
            unit: TemplateIngredientUnit.gram,
          ),
          'etwa 6 g von 50 g',
        ),
      ];

  for (final (name, text, take, item, conversion, second) in rows) {
    testWidgets('P10: $name: "$second"', (tester) async {
      final v = await _open(
        tester,
        text,
        take,
        item,
        conversion: conversion,
        mustNot: ['1.000 g da', '732 ml'],
      );

      expect(v.textsOf(v.row('l')), contains(second));
    });
  }

  testWidgets('P10: the free stock is without what another cooking holds', (
    tester,
  ) async {
    final v = await Vorbereiten.open(
      tester,
      run: vorbereitenRun([pickedLine('l', '200 g Möhren', 'moehren', 200)]),
      stock: [stockItem('moehren', 1000).copyWith(name: 'Möhren')],
      others: [
        otherRun({'moehren': 300}),
      ],
    );

    expect(v.textsOf(v.row('l')), contains('von 700 g'));
  });
}
