import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/kochmodus/application/cook_run_shopping_service.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/recipes_exceptions.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../kochmodus_fixtures.dart';
import 'cook_services_harness.dart';

ShoppingListNamesService _names(FakeShoppingListRepository list) =>
    ShoppingListNamesService(
      list,
      ShoppingListWriter(list, iconOfItem: (_) => null),
      now: () => cookRunStart,
    );

void main() {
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
      shopping: _names(list),
      parser: const TemplateIngredientParser(),
      icons: container.read(itemIconsProvider.notifier),
    );
  });

  CookRun run() => buildCookRun(
    lines: [
      textLine('line-0', '200 g Reis', settlement: const LineShopping()),
      textLine('line-1', 'Salz'),
      textLine('line-2', 'Zwiebeln', settlement: const LineShopping()),
      textLine('line-3', 'Pfeffer', settlement: const LineIgnored()),
    ],
  );

  test('puts the shopping lines on the list, then pauses the run', () async {
    await harness.start(run());

    await service.pause('recipe-t1');
    await harness.settle();

    final names = (await list.readAll()).map(_shown).toList();
    expect(names, hasLength(2));
    expect(names.join(' '), allOf(contains('Reis'), contains('Zwiebeln')));
    expect(names.join(' '), isNot(contains('Salz')));
    expect(names.join(' '), isNot(contains('Pfeffer')));
    expect((await harness.storedRun('recipe-t1'))!.step, CookRunStep.paused);
  });

  test('lists what this cooking needs: scaled, or the own amount', () async {
    await harness.start(
      buildCookRun(
        portions: 8,
        lines: [
          textLine('line-0', '200 g Sahne', settlement: const LineShopping()),
          textLine(
            'line-1',
            '100 g Butter',
            amount: 500,
            amountPortions: 8,
            settlement: const LineShopping(),
          ),
          textLine('line-2', 'Zwiebeln', settlement: const LineShopping()),
        ],
      ),
    );

    await service.pause('recipe-t1');
    await harness.settle();

    final names = (await list.readAll()).map(_shown).join('|');
    expect(names, contains('400 g Sahne'));
    expect(names, contains('500 g Butter'));
    expect(names, contains('Zwiebeln'));
    expect(names, isNot(contains('200 g')));
  });

  test('an own amount for other portions is scaled on the list', () async {
    await harness.start(
      buildCookRun(
        portions: 6,
        lines: [
          textLine(
            'line-0',
            '100 g Butter',
            amount: 100,
            amountPortions: 3,
            settlement: const LineShopping(),
          ),
        ],
      ),
    );

    await service.pause('recipe-t1');
    await harness.settle();

    final names = (await list.readAll()).map(_shown).join('|');
    expect(names, contains('200 g Butter'));
    expect(names, isNot(contains('100 g')));
  });

  // Source: K58 in lib/features/shoppinglist/CRITERIA.md and the decision of
  // 2026-11-25: the catalog name wins, also when the product is not on the
  // list yet, and the amount of the line stays as the note ("1/2 Zitronen").
  test(
    'a line goes on the list with the catalog name and its amount',
    () async {
      await harness.start(
        buildCookRun(
          lines: [
            textLine('line-0', '2 Zwiebeln', settlement: const LineShopping()),
            textLine('line-1', '2 EL Öl', settlement: const LineShopping()),
            textLine('line-2', '1/2 Zitrone', settlement: const LineShopping()),
            textLine(
              'line-3',
              'eine Paprika',
              settlement: const LineShopping(),
            ),
            textLine(
              'line-4',
              '2 Dosen Tomaten (à 400 g)',
              settlement: const LineShopping(),
            ),
          ],
        ),
      );

      await service.pause('recipe-t1');
      await harness.settle();

      final names = (await list.readAll()).map(_shown).toSet();
      expect(names, {
        '2 Zwiebeln',
        '2 EL Öl',
        '1/2 Zitronen',
        'Paprika',
        '800 g Tomaten',
      });
    },
  );

  // Source: K59 in lib/features/shoppinglist/CRITERIA.md (2026-11-25): the
  // quantity is the count of pieces of the structured line; amounts in
  // grams, ml, spoons or parts of a piece stay 1x with the amount as note.
  group('the quantity on the list comes from the structured line', () {
    Future<ShoppingListItem> put(String line) async {
      await harness.start(
        buildCookRun(
          lines: [textLine('line-0', line, settlement: const LineShopping())],
        ),
      );
      await service.pause('recipe-t1');
      await harness.settle();
      return (await list.readAll()).single;
    }

    test('"2 kleine Zwiebeln" goes on as two Zwiebeln', () async {
      final item = await put('2 kleine Zwiebeln');

      expect((item.name, item.quantity), ('Zwiebeln', 2));
    });

    test('"2 EL Öl" stays one with the amount as note', () async {
      final item = await put('2 EL Öl');

      expect((item.quantity, item.note), (1, '2 EL'));
    });

    test('"1 TL Salz" stays one with the amount as note', () async {
      final item = await put('1 TL Salz');

      expect((item.name, item.quantity, item.note), ('Salz', 1, '1 TL'));
    });

    test('"1/2 Zitrone" stays one with the note 1/2', () async {
      final item = await put('1/2 Zitrone');

      expect((item.name, item.quantity, item.note), ('Zitronen', 1, '1/2'));
    });

    test('"800 g Tomaten" stays one', () async {
      final item = await put('800 g Tomaten');

      expect((item.name, item.quantity, item.note), ('Tomaten', 1, '800 g'));
    });
  });

  test('the pieces the cook typed stay pieces on the list', () async {
    await harness.start(
      buildCookRun(
        lines: [
          textLine(
            'line-0',
            'Eier',
            amount: 3,
            amountUnit: TemplateIngredientUnit.piece,
            settlement: const LineShopping(),
          ),
        ],
      ),
    );

    await service.pause('recipe-t1');
    await harness.settle();

    final names = (await list.readAll()).map(_shown).toList();
    expect(names, ['3 Eier']);
  });

  test('a line the cook typed goes on the list as typed', () async {
    await harness.start(
      buildCookRun(
        portions: 8,
        lines: [
          textLine(
            'line-0',
            '100 g Feta',
            origin: CookLineOrigin.added,
            settlement: const LineShopping(),
          ),
        ],
      ),
    );

    await service.pause('recipe-t1');
    await harness.settle();

    final names = (await list.readAll()).map(_shown).toList();
    expect(names, ['100 g Feta']);
  });

  test('keeps the lines of the run as they were', () async {
    await harness.start(run());

    await service.pause('recipe-t1');
    await harness.settle();

    expect((await harness.storedRun('recipe-t1'))!.lines, run().lines);
  });

  test('a failed list write leaves the run open and rethrows', () async {
    await harness.start(run());
    list.saveAllShouldThrow = true;

    await expectLater(service.pause('recipe-t1'), throwsStateError);
    await harness.settle();

    expect((await harness.storedRun('recipe-t1'))!.step, CookRunStep.assign);
  });

  test('a list that is not saved leaves the run open and throws', () async {
    await harness.start(run());
    list.saveAllShouldFail = true;

    await expectLater(service.pause('recipe-t1'), throwsStateError);
    await harness.settle();

    expect((await harness.storedRun('recipe-t1'))!.step, CookRunStep.assign);
  });

  test('without a shopping line it only pauses, the list stays', () async {
    await harness.start(buildCookRun(lines: [textLine('line-0', 'Salz')]));

    await service.pause('recipe-t1');
    await harness.settle();

    expect(list.savedItems, isEmpty);
    expect((await harness.storedRun('recipe-t1'))!.step, CookRunStep.paused);
  });

  test('waits for the writes of the run that are still queued', () async {
    await harness.start(run());
    // Not awaited: pause must see the line this change settles.
    final change = harness.runs.mutate(
      'recipe-t1',
      (run) => run.copyWith(
        lines: [
          for (final line in run.lines)
            if (line.id == 'line-1')
              line.copyWith(settlement: const LineShopping())
            else
              line,
        ],
      ),
    );

    await service.pause('recipe-t1');
    await change;

    final names = (await list.readAll()).map(_shown).join(' ');
    expect(names, contains('Salz'));
  });

  group('the drawn icon a line takes to the list (#967)', () {
    const stored = ItemIcon(name: 'reis', generation: 1);
    const known = ItemIcon(name: 'hack', generation: 1);

    /// The service with the icons of [container], and the run with "Reis"
    /// to buy of the recipe "t1".
    Future<ItemIcon?> riceIcon(void Function(ItemIcons icons) report) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final icons = container.read(itemIconsProvider.notifier);
      report(icons);
      final withIcons = CookRunShoppingService(
        runs: harness.runs,
        shopping: _names(list),
        parser: const TemplateIngredientParser(),
        icons: icons,
      );
      await harness.start(run());

      await withIcons.pause('recipe-t1');
      await harness.settle();

      final items = await list.readAll();
      expect(items.map((item) => item.name), contains('Reis'));
      return items.firstWhere((item) => item.name == 'Reis').icon;
    }

    test('the icon stored on the recipe goes first', () async {
      final icon = await riceIcon(
        (icons) => icons
          ..report('vorrat', [(itemId: 'v1', name: 'Reis', icon: known)])
          ..report('recipes', [
            (
              itemId: recipeLineIconId('t1', '200 g Reis'),
              name: 'reis',
              icon: stored,
            ),
          ]),
      );

      expect(icon, stored);
    });

    test('else a known icon of that food', () async {
      final icon = await riceIcon(
        (icons) =>
            icons.report('vorrat', [(itemId: 'v1', name: 'reis', icon: known)]),
      );

      expect(icon, known);
    });

    test('else none', () async {
      final icon = await riceIcon((icons) {});

      expect(icon, isNull);
    });

    test('a known "nothing fits" is no icon', () async {
      final icon = await riceIcon(
        (icons) => icons.report('vorrat', [
          (
            itemId: 'v1',
            name: 'Reis',
            icon: const ItemIcon(name: null, generation: 1),
          ),
        ]),
      );

      expect(icon, isNull);
    });
  });

  test('a run that is gone throws and writes no list', () async {
    await expectLater(
      service.pause('recipe-t1'),
      throwsA(isA<CookRunGoneException>()),
    );

    expect(list.savedItems, isEmpty);
  });
}

// An entry as the list shows it: the amount note or the count in front of
// the product.
String _shown(ShoppingListItem item) => [
  ?item.note,
  if (item.note == null && item.quantity > 1) '${item.quantity}',
  item.name,
].join(' ');
