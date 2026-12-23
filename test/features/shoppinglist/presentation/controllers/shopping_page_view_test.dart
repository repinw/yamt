import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_recently_used.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_ticks_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_tray_lists.dart';

import '../../../../helpers/household_members_overrides.dart';
import '../../../../helpers/memory_app_preferences.dart';
import '../../support/fake_shopping_list_repository.dart';

final _now = DateTime(2026, 12, 22, 10);

ShoppingListItem _item(
  String name, {
  bool isPrivate = false,
  bool isDone = false,
  bool isFavorite = false,
  bool isArchived = false,
  int minute = 0,
  DateTime? doneAt,
  List<String> recipes = const [],
}) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: isArchived ? 0 : 1,
  estimatedUnitPrice: 0,
  isDone: isDone,
  isFavorite: isFavorite,
  isArchived: isArchived,
  isPrivate: isPrivate,
  addedAt: DateTime(2026, 12, 20, 8, minute),
  doneAt: doneAt,
  recipes: recipes,
);

final _empty = ShoppingSuggestionList(const []);

class _Setup {
  new(this.container, this.repository);

  final ProviderContainer container;
  final FakeShoppingListRepository repository;

  AsyncValue<ShoppingPageView> view() =>
      container.read(shoppingPageViewProvider);

  ShoppingTrayLists tray([ShoppingSuggestionList? suggestions]) =>
      container.read(shoppingTrayListsProvider(suggestions ?? _empty));

  ShoppingPageView get data => view().requireValue;

  Future<void> pick(ShoppingListScope scope) => container
      .read(shoppingListScopeControllerProvider.notifier)
      .select(scope);
}

Future<_Setup> _open(List<ShoppingListItem> items, {int members = 2}) async {
  final repository = FakeShoppingListRepository(initialItems: items);
  final container = ProviderContainer(
    overrides: [
      shoppingListRepositoryProvider.overrideWithValue(repository),
      appUpdateStatusProvider.overrideWith((ref) => const Stream.empty()),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => _now),
      ...householdMembersOverrides(memberCount: members),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(repository.dispose);
  final keep = container.listen(shoppingPageViewProvider, (_, _) {});
  addTearDown(keep.close);
  // Waits for the list and for the household members.
  await container.read(shoppingListControllerProvider.future);
  await Future<void>.delayed(const Duration(milliseconds: 50));
  return _Setup(container, repository);
}

List<String> _names(Iterable<ShoppingListItem> items) => [
  for (final item in items) item.name,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final stored = [
    _item('Milch', minute: 2),
    _item('Brot', minute: 1),
    _item('Deo', isPrivate: true, minute: 3),
    _item('Zahnpasta', isPrivate: true, minute: 4, isFavorite: true),
    _item(
      'Eier',
      isDone: true,
      doneAt: _now.subtract(const Duration(hours: 1)),
    ),
    _item(
      'Rasierer',
      isPrivate: true,
      isDone: true,
      doneAt: _now.subtract(const Duration(hours: 2)),
    ),
    _item('Quark', isFavorite: true, isArchived: true),
  ];

  test('loads with the list', () async {
    final repository = FakeShoppingListRepository(initialItems: stored);
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repository),
        appUpdateStatusProvider.overrideWith((ref) => const Stream.empty()),
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        clockProvider.overrideWithValue(() => _now),
        ...householdMembersOverrides(memberCount: 2),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(repository.dispose);
    final states = <bool>[];
    container.listen(shoppingPageViewProvider, (_, next) {
      states.add(next.hasValue);
    }, fireImmediately: true);

    await container.read(shoppingListControllerProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(states.first, isFalse, reason: 'loading first');
    expect(states.last, isTrue);
  });

  group('a household of two', () {
    test('shows the household list first: its open entries in the order of '
        'adding, counted', () async {
      final app = await _open(stored);

      final view = app.data;
      expect(view.scope, ShoppingListScope.household);
      expect(_names(view.filter.entries), ['Brot', 'Milch']);
      expect(view.openCount, 2);
    });

    test('counts the open entries of every list for the switch', () async {
      final app = await _open(stored);

      expect(app.data.scopeCounts, {
        ShoppingListScope.household: 2,
        ShoppingListScope.private: 2,
        ShoppingListScope.both: 4,
      });
    });

    test('the tray of the household has the household favorites and ticked '
        'entries only', () async {
      final app = await _open(stored);

      final view = app.data;
      final tray = app.tray();
      expect(_names(tray.favorites.map((f) => f.item)), ['Quark']);
      expect(
        [
          for (final tile in tray.recent)
            if (tile is ShoppingTickedTile) tile.item.name,
        ],
        ['Eier'],
      );
      expect(view.bought.keys, ['Eier']);
    });

    test('the private list shows its own entries, counts and tray', () async {
      final app = await _open(stored);

      await app.pick(ShoppingListScope.private);

      final view = app.data;
      expect(view.scope, ShoppingListScope.private);
      expect(_names(view.filter.entries), ['Deo', 'Zahnpasta']);
      expect(view.openCount, 2);
      expect(_names(app.tray().favorites.map((f) => f.item)), ['Zahnpasta']);
      expect(view.bought.keys, ['Rasierer']);
      expect(view.scopeCounts[ShoppingListScope.household], 2);
    });

    test('both lists show every entry, mixed in the order of adding', () async {
      final app = await _open(stored);

      await app.pick(ShoppingListScope.both);

      final view = app.data;
      expect(_names(view.filter.entries), [
        'Brot',
        'Milch',
        'Deo',
        'Zahnpasta',
      ]);
      expect(view.openCount, 4);
      expect(view.bought.keys.toSet(), {'Eier', 'Rasierer'});
      expect(_names(app.tray().favorites.map((f) => f.item)), [
        'Quark',
        'Zahnpasta',
      ]);
    });

    test('the choice is kept for the next view', () async {
      final app = await _open(stored);

      await app.pick(ShoppingListScope.private);

      expect(
        app.container.read(shoppingListScopeControllerProvider),
        ShoppingListScope.private,
      );
    });
  });

  group('alone in the household', () {
    test('both lists are one: everything shows, whatever was picked', () async {
      final app = await _open(stored, members: 1);

      final view = app.data;
      expect(view.scope, ShoppingListScope.both);
      expect(_names(view.filter.entries), [
        'Brot',
        'Milch',
        'Deo',
        'Zahnpasta',
      ]);
      expect(view.openCount, 4);
    });
  });

  group('the recipe chips', () {
    final withRecipes = [
      _item('Hack', minute: 1, recipes: ['Lasagne', 'Chili']),
      _item('Bohnen', minute: 2, recipes: ['Chili']),
      _item('Milch', minute: 3),
    ];

    test(
      'list the recipes of the open entries; none picked shows all',
      () async {
        final app = await _open(withRecipes);

        final filter = app.data.filter;
        expect(filter.chips, ['Lasagne', 'Chili']);
        expect(filter.picked, isNull);
        expect(_names(filter.entries), ['Hack', 'Bohnen', 'Milch']);
      },
    );

    test('a picked recipe shows its entries alone', () async {
      final app = await _open(withRecipes);

      app.container
          .read(shoppingRecipePickControllerProvider.notifier)
          .pick('Chili');

      final filter = app.data.filter;
      expect(filter.picked, 'Chili');
      expect(_names(filter.entries), ['Hack', 'Bohnen']);
    });

    test('a recipe that no open entry is for any more counts as all', () async {
      final app = await _open(withRecipes);
      app.container
          .read(shoppingRecipePickControllerProvider.notifier)
          .pick('Lasagne');
      expect(_names(app.data.filter.entries), ['Hack']);

      await app.container
          .read(shoppingListControllerProvider.notifier)
          .setDone('Hack', done: true);

      final filter = app.data.filter;
      expect(filter.picked, isNull);
      expect(_names(filter.entries), ['Bohnen', 'Milch']);
    });

    test('picking null shows all again', () async {
      final app = await _open(withRecipes);
      app.container.read(shoppingRecipePickControllerProvider.notifier)
        ..pick('Chili')
        ..pick(null);

      expect(_names(app.data.filter.entries), ['Hack', 'Bohnen', 'Milch']);
    });
  });

  group('a tick that is not saved yet', () {
    test('counts at once: the entry is no longer open, yet it stays among '
        'the rows for a moment and is not yet bought', () async {
      final app = await _open([
        _item('Milch', minute: 1),
        _item('Brot', minute: 2),
      ]);
      final saving = Completer<bool>();
      final milch = app.data.filter.entries.first;

      unawaited(
        app.container
            .read(shoppingListTicksControllerProvider.notifier)
            .toggle(milch, save: ({required done}) => saving.future),
      );
      await Future<void>.delayed(Duration.zero);

      final view = app.data;
      expect(view.openCount, 1);
      expect(_names(view.filter.entries), ['Milch', 'Brot']);
      expect(view.bought, isEmpty, reason: 'still in the rows');
      expect(view.scopeCounts[ShoppingListScope.household], 2);
      saving.complete(true);
    });

    test('an entry put back at once is open again', () async {
      final app = await _open([
        _item('Milch', minute: 1, isDone: true, doneAt: _now),
      ]);
      final saving = Completer<bool>();
      final milch = app.data.bought['Milch']!;

      unawaited(
        app.container
            .read(shoppingListTicksControllerProvider.notifier)
            .toggle(milch, save: ({required done}) => saving.future),
      );
      await Future<void>.delayed(Duration.zero);

      expect(app.data.openCount, 1);
      expect(app.data.bought, isEmpty);
      saving.complete(true);
    });
  });

  group('what runs out', () {
    test('the stock suggestions come to the tray of the view', () async {
      final app = await _open(stored);

      final tray = app.tray(
        ShoppingSuggestionList(const [
          ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ]),
      );

      expect(tray.runningOut.map((s) => s.name), ['Skyr']);
    });

    test('a product that is on the list does not run out again', () async {
      final app = await _open(stored);

      final tray = app.tray(
        ShoppingSuggestionList(const [
          ShoppingSuggestion(name: 'Milch', isOutOfStock: true),
        ]),
      );

      expect(tray.runningOut, isEmpty);
    });
  });
}
