import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

import '../../support/fake_shopping_list_repository.dart';

final _t0 = DateTime(2026, 12, 22, 9);

ShoppingListItem _item(
  String name, {
  int quantity = 1,
  bool isDone = false,
  bool isFavorite = false,
  bool isArchived = false,
  String? note,
  DateTime? addedAt,
  DateTime? doneAt,
  List<String> recipes = const [],
  int repeatEveryDays = 0,
  String? brand,
  bool isPrivate = false,
}) => ShoppingListItem(
  id: name,
  name: name,
  brand: brand,
  isPrivate: isPrivate,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: quantity,
  estimatedUnitPrice: 0,
  isDone: isDone,
  isFavorite: isFavorite,
  isArchived: isArchived,
  note: note,
  addedAt: addedAt,
  doneAt: doneAt,
  recipes: recipes,
  repeatEveryDays: repeatEveryDays,
);

class _Setup {
  new(this.repository, this.container, this.clock);

  final FakeShoppingListRepository repository;
  final ProviderContainer container;
  final _Clock clock;

  ShoppingListController get controller =>
      container.read(shoppingListControllerProvider.notifier);

  List<ShoppingListItem> get items =>
      container.read(shoppingListControllerProvider).requireValue;

  ShoppingListItem named(String name) =>
      items.singleWhere((item) => item.name == name);
}

class _Clock {
  DateTime now = _t0;
  DateTime call() => now;
}

Future<_Setup> _open(List<ShoppingListItem> stored) async {
  final repository = FakeShoppingListRepository(initialItems: stored);
  final clock = _Clock();
  final container = ProviderContainer(
    overrides: [
      shoppingListRepositoryProvider.overrideWithValue(repository),
      appUpdateStatusProvider.overrideWith((ref) => const Stream.empty()),
      clockProvider.overrideWithValue(clock.call),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(repository.dispose);
  final subscription = container.listen(
    shoppingListControllerProvider,
    (_, _) {},
  );
  addTearDown(subscription.close);
  await container.read(shoppingListControllerProvider.future);
  return _Setup(repository, container, clock);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('setNote', () {
    test('stores the trimmed note', () async {
      final app = await _open([_item('Milk')]);

      expect(await app.controller.setNote('Milk', '  Bio, 1 l '), isTrue);

      expect(app.named('Milk').note, 'Bio, 1 l');
      expect(app.repository.savedItems.single.note, 'Bio, 1 l');
    });

    test('an empty note takes the note away', () async {
      final app = await _open([_item('Milk', note: '1 l')]);

      expect(await app.controller.setNote('Milk', '   '), isTrue);

      expect(app.named('Milk').note, isNull);
    });

    test('the same note writes nothing', () async {
      final app = await _open([_item('Milk', note: '1 l')]);

      expect(await app.controller.setNote('Milk', '1 l '), isTrue);

      expect(app.repository.savedItems, isEmpty, reason: 'no save happened');
    });

    test('an entry that is off the list keeps what it has', () async {
      final app = await _open([
        _item('Milk', quantity: 0, isArchived: true, isFavorite: true),
      ]);

      await app.controller.setNote('Milk', 'Bio');

      expect(app.named('Milk').note, isNull);
      expect(app.repository.savedItems, isEmpty);
    });

    test('an unknown entry changes nothing', () async {
      final app = await _open([_item('Milk')]);

      expect(await app.controller.setNote('Gone', 'x'), isTrue);

      expect(app.named('Milk').note, isNull);
      expect(app.repository.savedItems, isEmpty);
    });

    test('a failed save puts the old note back and says so', () async {
      final app = await _open([_item('Milk', note: '1 l')]);
      app.repository.saveAllShouldFail = true;
      final states = <String?>[];
      app.container.listen(shoppingListControllerProvider, (_, next) {
        states.add(next.value?.single.note);
      });

      expect(await app.controller.setNote('Milk', 'Bio'), isFalse);

      expect(states, ['Bio', '1 l'], reason: 'optimistic, then rolled back');
      expect(app.named('Milk').note, '1 l');
    });
  });

  group('saveAsFavorite', () {
    test(
      'a product that is not stored becomes a favorite off the list',
      () async {
        final app = await _open([_item('Bread')]);

        final saved = await app.controller.saveAsFavorite(_item('Skyr'));

        expect(saved, isTrue);
        final skyr = app.named('Skyr');
        expect(skyr.isFavorite, isTrue);
        expect(skyr.isOpen, isFalse);
        expect(skyr.isArchived, isTrue);
        expect(skyr.quantity, 0);
        expect(app.named('Bread').isFavorite, isFalse);
      },
    );

    test(
      'a product that is on the list becomes a favorite where it is',
      () async {
        final app = await _open([_item('Skyr', quantity: 2)]);

        await app.controller.saveAsFavorite(_item('Skyr'));

        expect(app.items, hasLength(1));
        expect(
          (app.named('Skyr').isFavorite, app.named('Skyr').quantity),
          (true, 2),
        );
      },
    );

    test('a failed save leaves the list as it was', () async {
      final app = await _open([_item('Bread')]);
      app.repository.saveAllShouldFail = true;

      expect(await app.controller.saveAsFavorite(_item('Skyr')), isFalse);

      expect(app.items.map((item) => item.name), ['Bread']);
    });
  });

  group('ticking and taking back', () {
    test('a tick stores when it was ticked and keeps the place and the '
        'amount', () async {
      final added = _t0.subtract(const Duration(days: 1));
      final app = await _open([_item('Milk', quantity: 3, addedAt: added)]);
      app.clock.now = _t0.add(const Duration(minutes: 5));

      await app.controller.setDone('Milk', done: true);

      final milk = app.named('Milk');
      expect((milk.isDone, milk.quantity), (true, 3));
      expect(milk.doneAt, _t0.add(const Duration(minutes: 5)));
      expect(milk.addedAt, added);
    });

    test('taking it back keeps place, amount, note and recipe', () async {
      final added = _t0.subtract(const Duration(days: 1));
      final app = await _open([
        _item(
          'Milk',
          quantity: 3,
          isDone: true,
          addedAt: added,
          doneAt: _t0,
          note: '1 l',
          recipes: ['Lasagne'],
        ),
      ]);

      await app.controller.setDone('Milk', done: false);

      final milk = app.named('Milk');
      expect(milk.isDone, isFalse);
      expect((milk.quantity, milk.note, milk.addedAt), (3, '1 l', added));
      expect(milk.recipes, ['Lasagne']);
    });

    test('a failed tick leaves the entry open and loses nothing', () async {
      final app = await _open([_item('Milk'), _item('Bread')]);
      app.repository.saveAllShouldFail = true;

      expect(await app.controller.setDone('Milk', done: true), isFalse);

      expect(app.items.map((item) => (item.name, item.isDone)), [
        ('Milk', false),
        ('Bread', false),
      ]);
      expect(app.named('Milk').doneAt, isNull);
    });
  });

  group('put back from "Zuletzt verwendet"', () {
    test(
      'a ticked entry comes back fresh, as the newest, with quantity 1',
      () async {
        final app = await _open([
          _item(
            'Milk',
            quantity: 3,
            isDone: true,
            addedAt: _t0.subtract(const Duration(days: 2)),
            doneAt: _t0.subtract(const Duration(days: 1)),
            note: '1 l',
            recipes: ['Lasagne'],
          ),
        ]);
        app.clock.now = _t0.add(const Duration(hours: 1));

        await app.controller.addSavedItem(app.named('Milk'));

        final milk = app.named('Milk');
        expect((milk.isOpen, milk.quantity), (true, 1));
        expect(milk.addedAt, _t0.add(const Duration(hours: 1)));
        expect(milk.note, isNull);
        expect(milk.recipes, isEmpty);
      },
    );

    test('an entry that is still to buy stays as it is', () async {
      final app = await _open([
        _item(
          'Milk',
          quantity: 3,
          addedAt: _t0.subtract(const Duration(days: 1)),
        ),
      ]);
      app.clock.now = _t0.add(const Duration(hours: 1));

      await app.controller.addSavedItem(app.named('Milk'));

      expect(app.named('Milk').quantity, 3);
      expect(app.named('Milk').addedAt, _t0.subtract(const Duration(days: 1)));
    });

    test('with an amount it comes back with that amount', () async {
      final app = await _open([
        _item('Milk', quantity: 0, isArchived: true, isFavorite: true),
      ]);

      await app.controller.addSavedItem(app.named('Milk'), quantity: 4);

      expect(app.named('Milk').quantity, 4);
      expect(app.named('Milk').isOpen, isTrue);
    });

    test('an entry that is no longer stored is added as a new entry from '
        'the given one', () async {
      final app = await _open([_item('Bread')]);
      final gone = _item(
        'Milk',
        brand: 'Weihenstephan',
        quantity: 2,
        isDone: true,
        doneAt: _t0,
        note: '1 l',
        recipes: ['Lasagne'],
      );
      app.clock.now = _t0.add(const Duration(hours: 1));

      expect(await app.controller.addSavedItem(gone, quantity: 3), isTrue);

      expect(app.items, hasLength(2));
      final milk = app.named('Milk');
      expect((milk.isOpen, milk.quantity), (true, 3));
      expect(milk.brand, 'Weihenstephan');
      expect(milk.addedAt, _t0.add(const Duration(hours: 1)));
      expect(milk.note, isNull);
      expect(milk.recipes, isEmpty);
      expect(milk.isPrivate, isFalse);
    });

    test('an entry that is no longer stored comes back on its own list '
        '(private stays private)', () async {
      final app = await _open(const []);

      await app.controller.addSavedItem(
        _item('Deo', isDone: true, doneAt: _t0, isPrivate: true),
      );

      expect(app.named('Deo').isOpen, isTrue);
      expect(app.named('Deo').isPrivate, isTrue);
    });

    test('a failed save keeps the entry where it was', () async {
      final app = await _open([_item('Milk', isDone: true, doneAt: _t0)]);
      app.repository.saveAllShouldFail = true;

      expect(await app.controller.addSavedItem(app.named('Milk')), isFalse);

      expect(app.named('Milk').isDone, isTrue);
      expect(app.named('Milk').doneAt, _t0);
    });
  });

  group('delete from "Zuletzt verwendet"', () {
    test(
      'a ticked entry that is no favorite and has no schedule is gone',
      () async {
        final app = await _open([
          _item('Milk', isDone: true, doneAt: _t0),
          _item('Bread'),
        ]);

        expect(await app.controller.removeItem('Milk'), isTrue);

        expect(app.items.map((item) => item.name), ['Bread']);
        expect(app.repository.savedItems.map((item) => item.name), ['Bread']);
      },
    );

    test('a ticked favorite stays as a favorite off the list', () async {
      final app = await _open([
        _item('Milk', isDone: true, isFavorite: true, doneAt: _t0, note: '1 l'),
      ]);

      await app.controller.removeItem('Milk');

      final milk = app.named('Milk');
      expect((milk.isFavorite, milk.isOpen, milk.isDone), (true, false, false));
      expect(milk.note, isNull);
    });

    test('a ticked entry with a schedule stays, off the list', () async {
      final app = await _open([
        _item('Milk', isDone: true, doneAt: _t0, repeatEveryDays: 7),
      ]);

      await app.controller.removeItem('Milk');

      expect(app.named('Milk').isOpen, isFalse);
      expect(app.named('Milk').repeatEveryDays, 7);
    });

    test('a failed delete keeps the entry', () async {
      final app = await _open([_item('Milk', isDone: true, doneAt: _t0)]);
      app.repository.saveAllShouldFail = true;

      expect(await app.controller.removeItem('Milk'), isFalse);

      expect(app.items.map((item) => item.name), ['Milk']);
    });
  });

  group('recipe and times when adding', () {
    test('a new entry gets the time of adding and its recipe', () async {
      final app = await _open(const []);

      await app.controller.addItem(name: 'Hack', recipe: 'Lasagne');

      final hack = app.named('Hack');
      expect(hack.addedAt, _t0);
      expect(hack.recipes, ['Lasagne']);
      expect(hack.doneAt, isNull);
    });

    test('an entry added without a recipe has none', () async {
      final app = await _open(const []);

      await app.controller.addItem(name: 'Hack');

      expect(app.named('Hack').recipes, isEmpty);
    });

    test('adding the same product for a second recipe raises it, keeps its '
        'place and gathers both recipes once', () async {
      final app = await _open(const []);
      await app.controller.addItem(name: 'Hack', recipe: 'Lasagne');
      app.clock.now = _t0.add(const Duration(hours: 2));

      await app.controller.addItem(name: 'Hack', recipe: 'Chili', quantity: 2);
      await app.controller.addItem(name: 'Hack', recipe: 'Chili');

      final hack = app.named('Hack');
      expect(hack.quantity, 4);
      expect(hack.recipes, ['Lasagne', 'Chili']);
      expect(hack.addedAt, _t0, reason: 'a raised entry keeps its place');
    });

    test('a ticked entry added again comes back as the newest with the new '
        'recipe alone', () async {
      final app = await _open([
        _item(
          'Hack',
          isDone: true,
          addedAt: _t0.subtract(const Duration(days: 1)),
          doneAt: _t0.subtract(const Duration(hours: 5)),
          recipes: ['Lasagne'],
        ),
      ]);

      await app.controller.addItem(name: 'Hack', recipe: 'Chili');

      final hack = app.named('Hack');
      expect(hack.isOpen, isTrue);
      expect(hack.recipes, ['Chili']);
      expect(hack.addedAt, _t0);
    });

    test('several entries added together stand in the order given', () async {
      final app = await _open(const []);

      await app.controller.addItemsWithRevert([
        (name: 'Milch', brand: null, note: null, quantity: 1),
        (name: 'Brot', brand: null, note: null, quantity: 1),
        (name: 'Eier', brand: null, note: null, quantity: 1),
      ]);

      final byTime = [...app.items]
        ..sort((a, b) => a.addedAt!.compareTo(b.addedAt!));
      expect(byTime.map((item) => item.name), ['Milch', 'Brot', 'Eier']);
    });

    test('a failed add loses nothing and adds nothing', () async {
      final app = await _open([_item('Milk')]);
      app.repository.saveAllShouldFail = true;

      expect(
        await app.controller.addItem(name: 'Hack', recipe: 'Lasagne'),
        isFalse,
      );

      expect(app.items.map((item) => item.name), ['Milk']);
    });
  });
}
