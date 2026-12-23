import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_sheet_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_shopping_list_repository.dart';

const _old = 'https://x.test/old.jpg';
const _new = 'https://x.test/new.jpg';

const _tied = ShoppingListItem(
  id: 'milk',
  name: 'Vollmilch',
  normalizedName: 'vollmilch',
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
  stock: (itemId: 'v1', imageUrl: _old),
);

/// Opens the page over [repository] with the images of [stockImages], which
/// a test changes to move the page to a new map.
Future<void> _pump(
  WidgetTester tester,
  FakeShoppingListRepository repository,
  ValueNotifier<Map<String, String>> stockImages,
) async {
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(shelves.dispose);
  addTearDown(repository.dispose);
  final container = ProviderContainer(
    overrides: [
      shoppingListRepositoryProvider.overrideWithValue(repository),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      ...householdMembersOverrides(memberCount: 1),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ValueListenableBuilder(
          valueListenable: stockImages,
          builder: (_, images, _) => ShoppingListPage(stockImages: images),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 11));
  });
}

void main() {
  testWidgets('opening the page stores the current image on the tied entry', (
    tester,
  ) async {
    final repository = FakeShoppingListRepository(initialItems: [_tied]);

    await _pump(tester, repository, ValueNotifier({'v1': _new}));

    expect(repository.stockImageCalls, [
      {'milk': (itemId: 'v1', imageUrl: _new)},
    ]);
  });

  testWidgets('an empty map writes nothing', (tester) async {
    final repository = FakeShoppingListRepository(initialItems: [_tied]);

    await _pump(tester, repository, ValueNotifier(const {}));

    expect(repository.stockImageCalls, isEmpty);
    expect(repository.savedItems, isEmpty);
  });

  testWidgets('a map without a change of image writes nothing', (tester) async {
    final repository = FakeShoppingListRepository(initialItems: [_tied]);

    await _pump(tester, repository, ValueNotifier({'v1': _old}));

    expect(repository.stockImageCalls, isEmpty);
    expect(repository.savedItems, isEmpty);
  });

  testWidgets('a new map while the page is open stores the new image', (
    tester,
  ) async {
    final repository = FakeShoppingListRepository(initialItems: [_tied]);
    final images = ValueNotifier({'v1': _old});
    await _pump(tester, repository, images);
    expect(repository.stockImageCalls, isEmpty);
    expect(repository.savedItems, isEmpty);

    images.value = {'v1': _new};
    await tester.pumpAndSettle();

    expect(repository.stockImageCalls, [
      {'milk': (itemId: 'v1', imageUrl: _new)},
    ]);
  });

  testWidgets('a map with the same content does not write again', (
    tester,
  ) async {
    final repository = FakeShoppingListRepository(initialItems: [_tied]);
    final images = ValueNotifier({'v1': _new});
    await _pump(tester, repository, images);
    final afterOpen = repository.stockImageCalls.length;
    expect(afterOpen, 1, reason: 'stored once on opening');

    images.value = {'v1': _new};
    await tester.pumpAndSettle();

    expect(repository.stockImageCalls, hasLength(afterOpen));
    expect(repository.savedItems, isEmpty);
  });

  testWidgets('a failing write does not break the page', (tester) async {
    final repository = FakeShoppingListRepository(initialItems: [_tied])
      ..updateStockImagesShouldThrow = true;

    await _pump(tester, repository, ValueNotifier({'v1': _new}));

    expect(repository.stockImageCalls, hasLength(1), reason: 'it tried');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new map moves the tile and the open details sheet to the '
      'new image', (tester) async {
    final repository = FakeShoppingListRepository(initialItems: [_tied]);
    final images = ValueNotifier({'v1': _old});
    await _pump(tester, repository, images);
    final tile = find.byKey(ShoppingListPageKeys.tile('Vollmilch'));
    await tester.longPress(tile);
    await tester.pumpAndSettle();
    final sheet = find.byType(ShoppingSheetHeader);
    expect(sheet, findsOneWidget, reason: 'the details sheet is open');

    images.value = {'v1': _new};
    await tester.pumpAndSettle();

    Finder image(Finder of, String url) => find.descendant(
      of: of,
      matching: find.byWidgetPredicate(
        (w) => w is AppCachedNetworkImage && w.imageUrl == url,
      ),
    );
    expect(image(tile, _new), findsWidgets, reason: 'tile shows B');
    expect(image(tile, _old), findsNothing, reason: 'tile no longer A');
    expect(image(sheet, _new), findsWidgets, reason: 'sheet shows B');
    expect(image(sheet, _old), findsNothing, reason: 'sheet no longer A');
    expect(tester.takeException(), isNull);
  });
}
