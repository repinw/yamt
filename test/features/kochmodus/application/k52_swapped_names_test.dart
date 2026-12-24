import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/kochmodus/application/cook_line_named.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_line.dart';
import 'package:yamt/features/kochmodus/application/cook_run_shopping_service.dart';
import 'package:yamt/features/kochmodus/application/cook_said_weight.dart';
import 'package:yamt/features/kochmodus/domain/cook_meal_name.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../kochmodus_fixtures.dart';
import 'cook_services_harness.dart';

// K52: a swapped line carries its new name wherever this cooking names the
// line; the sentence of the recipe stays as it is.
void main() {
  const parser = TemplateIngredientParser();

  group('cookLinesSwappedFrom', () {
    final swapped = textLine('a', '800 g Spitzkohl');

    test('K52: the old food names the swapped line', () {
      expect(cookLinesSwappedFrom('Spitzkohl', [swapped], {'a': 'Chinakohl'}), {
        'a',
      });
    });

    test('K52: the old food is not case sensitive', () {
      expect(cookLinesSwappedFrom('spitzkohl', [swapped], {'a': 'Chinakohl'}), {
        'a',
      });
    });

    test('K52: another line with that food keeps it, the swapped is not', () {
      final lines = [swapped, textLine('b', '200 g Spitzkohl')];

      expect(
        cookLinesSwappedFrom('Spitzkohl', lines, {'a': 'Chinakohl'}),
        isEmpty,
      );
    });

    test('K52: the new food is no old food', () {
      expect(
        cookLinesSwappedFrom('Chinakohl', [swapped], {'a': 'Chinakohl'}),
        isEmpty,
      );
    });

    test('K52: without a swap no line is swapped from anything', () {
      expect(cookLinesSwappedFrom('Spitzkohl', [swapped], const {}), isEmpty);
    });

    test('K52: another food names no swapped line', () {
      expect(
        cookLinesSwappedFrom('Reis', [swapped], {'a': 'Chinakohl'}),
        isEmpty,
      );
    });
  });

  group('cookLineNamed with swaps', () {
    final swapped = textLine('a', '800 g Spitzkohl');
    const swaps = {'a': 'Chinakohl'};

    test('K52: "Chinakohl" means the swapped line', () {
      expect(cookLineNamed('Chinakohl', [swapped], swaps: swaps)?.id, 'a');
    });

    test('K52: "Spitzkohl" means the swapped line too', () {
      expect(cookLineNamed('Spitzkohl', [swapped], swaps: swaps)?.id, 'a');
    });

    test('K52: "Spitzkohl" means the other line "200 g Spitzkohl"', () {
      final lines = [swapped, textLine('b', '200 g Spitzkohl')];

      expect(cookLineNamed('Spitzkohl', lines, swaps: swaps)?.id, 'b');
    });

    test('K52: two lines named "Chinakohl" name none', () {
      final lines = [swapped, textLine('b', 'Chinakohl')];

      expect(cookLineNamed('Chinakohl', lines, swaps: swaps), isNull);
    });
  });

  group('cookLineForFood with swaps', () {
    CookRunLineFinder find(List<String> texts, Map<String, String> swaps) =>
        (name) => cookLineForFood(
          name,
          lines: [
            for (var i = 0; i < texts.length; i++)
              textLine('l$i', texts[i], settlement: assigned({'x$i': 100})),
          ],
          items: const {},
          localeCode: 'de',
          swaps: swaps,
        )?.id;

    test('K52: "Chinakohl" finds the swapped line', () {
      expect(find(['800 g Spitzkohl'], {'l0': 'Chinakohl'})('Chinakohl'), 'l0');
    });

    test('K52: "Spitzkohl" finds the swapped line too', () {
      expect(find(['800 g Spitzkohl'], {'l0': 'Chinakohl'})('Spitzkohl'), 'l0');
    });

    test('K52: "Spitzkohl" finds the other line "200 g Spitzkohl"', () {
      final finder = find(
        ['800 g Spitzkohl', '200 g Spitzkohl'],
        {'l0': 'Chinakohl'},
      );

      expect(finder('Spitzkohl'), 'l1');
    });
  });

  group('cookRunLineLabel', () {
    final line = textLine('a', '800 g Spitzkohl');

    String label(String text, {String? swap}) {
      final base = textLine('a', text);
      final run = swap == null
          ? buildCookRun(lines: [base])
          : buildCookRun(lines: [base]).withSwap('a', swap);
      return cookRunLineLabel(run, base, parseKochmodusLine(parser, run, base));
    }

    test("K52: without a swap the label is the recipe's", () {
      expect(label(line.text), '800 g Spitzkohl');
    });

    test('K52: a swapped line is labelled with the new food', () {
      expect(label(line.text, swap: 'Chinakohl'), '800 g Chinakohl');
    });

    test('K52: "2 EL Mayonnaise" swapped for "Remoulade"', () {
      expect(label('2 EL Mayonnaise', swap: 'Remoulade'), '2 EL Remoulade');
    });

    test('K52: a line without a readable amount keeps its words', () {
      expect(label('1 Prise Salz', swap: 'Meersalz'), '1 Prise Meersalz');
    });

    test('K52: a line without an amount is the new food alone', () {
      expect(label('Salz', swap: 'Meersalz'), 'Meersalz');
    });

    test('K52: the label scales to the portions of the run', () {
      final base = textLine('a', '800 g Spitzkohl');
      final run = buildCookRun(
        portions: 2,
        lines: [base],
      ).withSwap('a', 'Chinakohl');

      expect(
        cookRunLineLabel(run, base, parseKochmodusLine(parser, run, base)),
        '400 g Chinakohl',
      );
    });
  });

  group('the name of a free meal', () {
    const counted = CookCounted();

    test('K52: one swapped line names the new food', () {
      final run = freeRun([
        textLine('a', '800 g Spitzkohl'),
      ], pots: counted).withSwap('a', 'Chinakohl');

      expect(
        cookMealName(run, countedMealPotId),
        const CookMealNamePlain('Chinakohl'),
      );
    });

    test('K52: the first two foods are named with the swap', () {
      final run = freeRun([
        textLine('a', '800 g Spitzkohl'),
        textLine('b', '200 g Reis'),
      ], pots: counted).withSwap('a', 'Chinakohl').withSwap('b', 'Basmati');

      expect(
        cookMealName(run, countedMealPotId),
        const CookMealNameWith(first: 'Chinakohl', second: 'Basmati'),
      );
    });

    test('K52: a recipe keeps its own name', () {
      final run = buildCookRun(lines: [textLine('a', '800 g Spitzkohl')])
          .withSwap('a', 'Chinakohl');

      expect(
        cookMealName(run, countedMealPotId),
        const CookMealNamePlain('Eintopf'),
      );
    });
  });

  group('the line "Ins Kochbuch" saves', () {
    test('K52: a swapped line is saved with the new food', () {
      final line = textLine('a', '800 g Spitzkohl');
      final run = buildCookRun(lines: [line]).withSwap('a', 'Chinakohl');

      expect(cookRecipeLineText(run, line, {}), '800 g Chinakohl');
    });

    test('K52: a swapped line with its own amount keeps that amount', () {
      final line = textLine('a', '800 g Spitzkohl', amount: 600);
      final run = buildCookRun(lines: [line]).withSwap('a', 'Chinakohl');

      expect(cookRecipeLineText(run, line, {}), '600 g Chinakohl');
    });

    test(
      'K52: a swapped line that took from the Vorrat names the new food',
      () {
        final line = textLine('a', 'Reis', settlement: assigned({'rice': 200}));
        final run = buildCookRun(lines: [line]).withSwap('a', 'Basmati');

        expect(
          cookRecipeLineText(run, line, byId([stockItem('rice', 800)])),
          '200 g Basmati',
        );
      },
    );

    test('K52: a line without a swap is saved as before', () {
      final line = textLine('a', '800 g Spitzkohl');

      expect(
        cookRecipeLineText(buildCookRun(lines: [line]), line, {}),
        '800 g Spitzkohl',
      );
    });
  });

  group('a swapped line on the shopping list', () {
    late CookHarness harness;
    late FakeShoppingListRepository list;
    late CookRunShoppingService service;

    setUp(() async {
      harness = await CookHarness.open();
      list = FakeShoppingListRepository();
      addTearDown(list.dispose);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      service = CookRunShoppingService(
        runs: harness.runs,
        shopping: ShoppingListNamesService(
          list,
          ShoppingListWriter(list, iconOfItem: (_) => null),
          now: () => cookRunStart,
        ),
        parser: parser,
        icons: container.read(itemIconsProvider.notifier),
      );
    });

    Future<String> shopped(CookRun run) async {
      await harness.start(run);
      await service.pause(run.id);
      await harness.settle();
      return (await list.readAll()).map(_shown).join('|');
    }

    test('K52: it goes on the list with the new food', () async {
      final names = await shopped(
        buildCookRun(
          lines: [
            textLine('a', '800 g Spitzkohl', settlement: const LineShopping()),
          ],
        ).withSwap('a', 'Chinakohl'),
      );

      expect(names, contains('800 g Chinakohl'));
      expect(names, isNot(contains('Spitzkohl')));
    });

    test('K52: a line that is not swapped keeps its food', () async {
      final names = await shopped(
        buildCookRun(
          lines: [
            textLine('a', '800 g Spitzkohl', settlement: const LineShopping()),
            textLine('b', '200 g Reis', settlement: const LineShopping()),
          ],
        ).withSwap('b', 'Basmati'),
      );

      expect(names, contains('800 g Spitzkohl'));
      expect(names, contains('200 g Basmati'));
      expect(names, isNot(contains('Reis')));
    });
  });
}

typedef CookRunLineFinder = String? Function(String name);

String _shown(ShoppingListItem item) => [
  ?item.note,
  if (item.note == null && item.quantity > 1) '${item.quantity}',
  item.name,
].join(' ');
