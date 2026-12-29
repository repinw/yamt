import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_food_picture.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_replenishment.dart';
import 'package:yamt/features/inventory/presentation/inventory_low_stock_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_low_stock_dialog.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

const _longName =
    'Fettarme H-Milch mit besonders langem Namen aus der Hochlandregion '
    'Donaudampfschifffahrtsgesellschaft';

/// Shows a page whose button "ask" runs [ask].
Future<void> _pump(
  WidgetTester tester,
  Future<void> Function(BuildContext context) ask, {
  ProviderContainer? container,
  Locale locale = const Locale('de'),
  double textScale = 1,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = MaterialApp(
    theme: AppTheme.dark(),
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => ask(context),
          child: const Text('ask'),
        ),
      ),
    ),
  );
  await tester.pumpWidget(
    container == null
        ? ProviderScope(child: app)
        : UncontrolledProviderScope(container: container, child: app),
  );
  await tester.tap(find.text('ask'));
  await tester.pumpAndSettle();
}

Finder _pictureOf(String name) => find.byWidgetPredicate(
  (widget) => widget is AppFoodPicture && widget.name == name,
  description: 'picture of $name',
);

void main() {
  setUpAll(loadRealFonts);

  for (final (label, before, line) in [
    ('at most a quarter left', 325, 'Vorrat ist bald leer'),
    ('nothing left', 200, 'Vorrat ist leer'),
  ]) {
    testWidgets('K1: $label: the question shows picture, name and "$line"', (
      tester,
    ) async {
      await pumpVorrat(
        tester,
        items: [pack('skyr', before, name: 'Skyr')],
        openItemId: 'skyr',
      );

      await eatGrams(tester, 200);

      final dialog = find.byType(AlertDialog);
      Finder inDialog(Finder finder) =>
          find.descendant(of: dialog, matching: finder);
      expect(lowStockQuestion, findsOneWidget);
      expect(inDialog(_pictureOf('Skyr')), findsOneWidget);
      expect(inDialog(find.text('Skyr')), findsOneWidget);
      expect(inDialog(find.text(line)), findsOneWidget);
    });
  }

  testWidgets('K1: the picture gets the photo and the icon of the food', (
    tester,
  ) async {
    final plain = InventoryItem.create(
      id: 'a',
      name: 'Skyr',
      entryDate: DateTime(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
      imageUrl: 'https://example.com/skyr.jpg',
    );
    final item = plain.copyWith(
      productSnapshot: plain.productSnapshot.copyWith(
        icon: const ItemIcon.given('yogurt'),
      ),
    );
    await _pump(
      tester,
      (context) => showInventoryLowStockDialog(context, [
        (item: item, shortage: InventoryShortage.runningLow),
      ]),
    );

    final picture = tester.widget<AppFoodPicture>(_pictureOf('Skyr'));
    expect(picture.imageUrl, item.imageUrl);
    expect(picture.imageUrl, isNotNull);
    expect(picture.icon, const ItemIcon.given('yogurt'));
  });

  testWidgets('K1: the English question names what is left', (tester) async {
    await _pump(
      tester,
      (context) => showInventoryLowStockDialog(context, [
        (item: pack('a', 100), shortage: InventoryShortage.runningLow),
        (item: pack('b', 0, name: 'Skyr'), shortage: InventoryShortage.empty),
      ]),
      locale: const Locale('en'),
    );

    expect(find.text('Stock is running low'), findsOneWidget);
    expect(find.text('Out of stock'), findsOneWidget);
    expect(find.text('Put it on the shopping list?'), findsOneWidget);
  });

  testWidgets('K1: a long name, the question and both buttons are whole at '
      'the largest font', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      (context) => showInventoryLowStockDialog(context, [
        (
          item: pack('a', 100, name: _longName),
          shortage: InventoryShortage.runningLow,
        ),
      ]),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);

    final name = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text(_longName),
        matching: find.byType(RichText),
      ),
    );
    expect(name.didExceedMaxLines, isFalse);
    expect(name.maxLines, isNull);
    const screen = Rect.fromLTWH(0, 0, 360, 740);
    for (final button in [lowStockQuestion, notNowButton, onTheListButton]) {
      final rect = tester.getRect(button);
      expect(screen.contains(rect.topLeft), isTrue);
      expect(screen.contains(rect.bottomRight), isTrue);
      expect(button.hitTestable(), findsOneWidget);
    }
  });

  testWidgets('K7: a meal that leaves two foods running low shows both in '
      'one question, and "Auf die Liste" puts both on the list', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 25, 12);
    InventoryItem food(String id, String name, int left) => pack(
      id,
      left,
      name: name,
    ).copyWith(lastConsumedAt: now.subtract(const Duration(minutes: 1)));
    final list = FakeShoppingListRepository();
    addTearDown(list.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository([
            food('a', 'Magerquark', 100),
            food('b', 'Skyr', 0),
            food('c', 'Reis', 400),
          ]),
        ),
        shoppingListRepositoryProvider.overrideWithValue(list),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    await _pump(
      tester,
      (context) => InventoryLowStockFlow.askAll(context, container, [
        (food('a', 'Magerquark', 300), 200),
        (food('b', 'Skyr', 200), 200),
        (food('c', 'Reis', 500), 100),
      ]),
      container: container,
    );

    expect(lowStockQuestion, findsOneWidget);
    expect(_pictureOf('Magerquark'), findsOneWidget);
    expect(_pictureOf('Skyr'), findsOneWidget);
    expect(find.text('Reis'), findsNothing);
    expect(find.text('Vorrat ist bald leer'), findsOneWidget);
    expect(find.text('Vorrat ist leer'), findsOneWidget);

    await tester.tap(onTheListButton);
    await tester.pumpAndSettle();
    expect(
      (await list.readAll()).map((item) => item.name),
      unorderedEquals(['Magerquark', 'Skyr']),
    );
  });
}
