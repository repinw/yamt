import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../acceptance/acceptance_harness.dart';
import '../support/fake_shopping_list_repository.dart';

/// The page in German over a repository that the test controls.
Future<void> _pumpWith(
  WidgetTester tester,
  FakeShoppingListRepository repository,
) async {
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(shelves.dispose);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      shoppingListRepositoryProvider.overrideWithValue(repository),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(repository.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ShoppingListPage(),
      ),
    ),
  );
}

String _progress(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(ShoppingListPageKeys.progressLabel)).data!;

String _sheetQuantity(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(ShoppingListPageKeys.sheetQuantity)).data!;

ShoppingListItem _saved(ShoppingAcceptance app, String id) =>
    app.repository.savedItems.singleWhere((item) => item.id == id);

List<(String, int)> _quantities(ShoppingAcceptance app) => [
  for (final item in app.repository.savedItems) (item.name, item.quantity),
];

Widget Function(Widget) _scaled(double scale) =>
    (page) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: page,
      ),
    );

void _screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('states', () {
    testWidgets('shows a loading view until the list arrives', (tester) async {
      final gate = Completer<List<ShoppingListItem>>();
      await _pumpWith(
        tester,
        FakeShoppingListRepository(onReadAll: () => gate.future),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete([entry('milk')]);
      await settle(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tileOf('milk'), findsOneWidget);
    });

    testWidgets('shows an error and retry loads the list again', (
      tester,
    ) async {
      var calls = 0;
      await _pumpWith(
        tester,
        FakeShoppingListRepository(
          onReadAll: () async {
            calls++;
            if (calls == 1) throw StateError('offline');
            return [entry('milk')];
          },
        ),
      );
      await settle(tester);

      expect(
        find.text('Einkaufsartikel konnten nicht geladen werden.'),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.text('Erneut versuchen'));

      expect(
        find.text('Einkaufsartikel konnten nicht geladen werden.'),
        findsNothing,
      );
      expect(tileOf('milk'), findsOneWidget);
    });
  });

  group('add line', () {
    testWidgets('a failed save says so and adds nothing', (tester) async {
      final app = await pumpShoppingPage(tester);
      app.repository.saveAllShouldFail = true;

      await openAddLine(tester);
      await typeAndSubmit(tester, 'Brot');

      expect(
        find.text(
          'Artikel konnte nicht hinzugefügt werden. Bitte erneut versuchen.',
        ),
        findsOneWidget,
      );
      expect(addedLabel('Brot'), findsNothing);
    });

    testWidgets('taking back the first of two adds to one entry takes both '
        'back', (tester) async {
      final app = await pumpShoppingPage(tester);

      await openAddLine(tester);
      await typeAndSubmit(tester, 'Brot');
      await typeAndSubmit(tester, '2 Eier');
      await typeAndSubmit(tester, 'brot');
      expect(_quantities(app), [('Brot', 2), ('Eier', 2)]);

      await tapAndSettle(
        tester,
        find.byKey(ShoppingListPageKeys.addSheetAdded(0)),
      );

      expect(_quantities(app), [('Eier', 2)]);
      expect(find.byKey(ShoppingListPageKeys.addSheetAdded(0)), findsNothing);
      expect(find.byKey(ShoppingListPageKeys.addSheetAdded(1)), findsOneWidget);
      expect(find.byKey(ShoppingListPageKeys.addSheetAdded(2)), findsNothing);
    });

    testWidgets('the line fits a small screen at large text', (tester) async {
      _screen(tester, const Size(320, 568));
      await pumpShoppingPage(
        tester,
        wrap: _scaled(2),
        suggestions: const AsyncData([
          ShoppingSuggestion(
            name: 'Frische Bio-Alpenmilch 3,5 % Fett',
            brand: 'Berchtesgadener Land',
            isLowStock: true,
          ),
        ]),
      );

      await openAddLine(tester);
      await typeInAddField(tester, '12 Frische Bio-Alpenmilch');

      expect(tester.takeException(), isNull);
    });
  });

  group('suggestions tab', () {
    const suggestions = AsyncData([
      ShoppingSuggestion(name: 'Milch', brand: 'Farm', purchaseCount: 2),
    ]);

    testWidgets('a tap adds the suggestion once and the tile goes', (
      tester,
    ) async {
      final app = await pumpShoppingPage(tester, suggestions: suggestions);
      await openTab(tester, 'Vorschläge · 1');
      expect(find.textContaining('2× gekauft'), findsOneWidget);

      await tapAndSettle(tester, find.text('Milch'));

      final milk = app.repository.savedItems.single;
      expect((milk.name, milk.brand, milk.quantity), ('Milch', 'Farm', 1));
      expect(find.textContaining('2× gekauft'), findsNothing);
      expect(
        find.text('Keine Vorschläge mehr. Alles steht auf der Liste.'),
        findsOneWidget,
      );
    });

    testWidgets('a failed save brings the suggestion back and says so', (
      tester,
    ) async {
      final app = await pumpShoppingPage(tester, suggestions: suggestions);
      app.repository
        ..saveAllShouldFail = true
        ..saveDelay = const Duration(milliseconds: 500);
      await openTab(tester, 'Vorschläge · 1');

      await tester.tap(find.text('Milch'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);

      expect(find.textContaining('2× gekauft'), findsOneWidget);
      expect(find.byType(AppSnackBarView), findsOneWidget);
      expect(find.textContaining('Liste · 0'), findsOneWidget);
    });

    testWidgets('many suggestions with long names do not overflow at large '
        'text', (tester) async {
      _screen(tester, const Size(360, 800));
      await pumpShoppingPage(
        tester,
        wrap: _scaled(2),
        suggestions: AsyncData([
          for (var index = 0; index < 20; index++)
            ShoppingSuggestion(
              name: 'Frische Bio-Alpenmilch 3,5 % Fett Nummer $index',
              brand: 'Berchtesgadener Land',
              isLowStock: true,
            ),
        ]),
      );

      await openTab(tester, 'Vorschläge · 20');
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -800),
      );
      await settle(tester);

      expect(tester.takeException(), isNull);
    });
  });

  group('progress and cart', () {
    testWidgets('counts the entries in the cart against all entries', (
      tester,
    ) async {
      await pumpShoppingPage(
        tester,
        items: [
          entry('milk'),
          entry('bread', isDone: true),
          entry('eggs'),
          entry('archived', isArchived: true),
        ],
      );

      expect(_progress(tester), '1 von 3 im Wagen');
      expect(tileOf('milk'), findsOneWidget);
      expect(tileOf('eggs'), findsOneWidget);
      expect(tileOf('bread'), findsNothing);
      expect(cartChipOf('bread'), findsOneWidget);
      expect(tileOf('archived'), findsNothing);
      expect(cartChipOf('archived'), findsNothing);
    });

    testWidgets('a tap ticks the entry, it lingers, then moves to the cart', (
      tester,
    ) async {
      final app = await pumpShoppingPage(
        tester,
        items: [entry('milk'), entry('eggs')],
      );

      await tester.tap(tileOf('milk'));
      await tester.pump();

      expect(_saved(app, 'milk').isDone, isTrue);
      expect(_progress(tester), '1 von 2 im Wagen');
      expect(tileOf('milk'), findsOneWidget);
      expect(cartChipOf('milk'), findsNothing);

      await tester.pump(
        AppShopping.tickLinger - const Duration(milliseconds: 1),
      );
      expect(tileOf('milk'), findsOneWidget);
      expect(cartChipOf('milk'), findsNothing);

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();

      expect(tileOf('milk'), findsNothing);
      expect(cartChipOf('milk'), findsOneWidget);
      expect(tileOf('eggs'), findsOneWidget);
    });

    testWidgets('a second tap while the tile lingers takes the tick back', (
      tester,
    ) async {
      final app = await pumpShoppingPage(tester, items: [entry('milk')]);

      await tester.tap(tileOf('milk'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(tileOf('milk'));
      await tester.pump();

      expect(_saved(app, 'milk').isDone, isFalse);
      expect(_progress(tester), startsWith('Antippen hakt ab'));

      await tester.pump(AppShopping.tickLinger * 2);
      await tester.pump();

      expect(tileOf('milk'), findsOneWidget);
      expect(cartChipOf('milk'), findsNothing);
    });

    testWidgets('a second tap takes the tick back while the first save is '
        'still on its way', (tester) async {
      final app = await pumpShoppingPage(tester, items: [entry('milk')]);
      app.repository.saveDelay = const Duration(seconds: 2);

      await tester.tap(tileOf('milk'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_progress(tester), '1 von 1 im Wagen');
      await tester.tap(tileOf('milk'));
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);

      expect(tileOf('milk'), findsOneWidget);
      expect(cartChipOf('milk'), findsNothing);
      expect(_saved(app, 'milk').isDone, isFalse);
    });

    testWidgets('a cart chip puts the entry back, and it does not linger as '
        'ticked', (tester) async {
      final app = await pumpShoppingPage(
        tester,
        items: [entry('milk', isDone: true)],
      );

      await tester.tap(cartChipOf('milk'));
      await tester.pump();
      await tester.pump();
      await tester.pump(AppShopping.tickLinger * 2);

      expect(_saved(app, 'milk').isDone, isFalse);
      expect(cartChipOf('milk'), findsNothing);
      expect(tileOf('milk'), findsOneWidget);
    });

    testWidgets('a failed save shows the message and the tile returns', (
      tester,
    ) async {
      final app = await pumpShoppingPage(tester, items: [entry('milk')]);
      app.repository.saveAllShouldFail = true;

      await tester.tap(tileOf('milk'));
      await tester.pump();
      await tester.pump();
      await tester.pump(AppShopping.tickLinger);
      await tester.pump();

      expect(find.byType(AppSnackBarView), findsOneWidget);
      expect(
        find.text('Die Einkaufsliste konnte nicht gespeichert werden.'),
        findsOneWidget,
      );
      expect(tileOf('milk'), findsOneWidget);
      expect(cartChipOf('milk'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });
  });

  group('shelves', () {
    testWidgets('the order switch shows the tiles by name, without '
        'headings', (tester) async {
      await pumpShoppingPage(
        tester,
        items: [entry('soap'), entry('milk'), entry('apples'), entry('zorbl')],
      );
      expect(shelfHeadingsInOrder(tester), isNotEmpty);

      await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.orderButton));

      expect(shelfHeadingsInOrder(tester), isEmpty);
      expect(find.text('A–Z'), findsOneWidget);
      expect(tilesInReadingOrder(tester, ['soap', 'milk', 'apples', 'zorbl']), [
        'apples',
        'milk',
        'soap',
        'zorbl',
      ]);
    });

    testWidgets('a failed shelf save says so and remembers nothing', (
      tester,
    ) async {
      final app = await pumpShoppingPage(tester, items: [entry('zorbl')]);
      app.shelves.failSaves = true;

      await longPressAndSettle(tester, tileOf('zorbl'));
      await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetShelf));
      await tapAndSettle(
        tester,
        find.byKey(ShoppingListPageKeys.shelfRemember),
      );

      expect(
        find.text(
          'Das Regal konnte nicht gespeichert werden. Bitte erneut '
          'versuchen.',
        ),
        findsOneWidget,
      );
      expect(app.shelves.choices, isEmpty);
    });
  });

  group('entry sheet', () {
    testWidgets('minus is disabled at one', (tester) async {
      final app = await pumpShoppingPage(tester, items: [entry('milk')]);
      await longPressAndSettle(tester, tileOf('milk'));

      await tester.tap(find.byTooltip('Menge verringern'));
      await settle(tester);

      expect(_sheetQuantity(tester), '1');
      expect(app.repository.savedItems, isEmpty);
    });

    testWidgets('plus and minus save at once', (tester) async {
      final app = await pumpShoppingPage(
        tester,
        items: [entry('milk', quantity: 2)],
      );
      await longPressAndSettle(tester, tileOf('milk'));

      await tapAndSettle(tester, find.byTooltip('Menge erhöhen'));
      expect(_sheetQuantity(tester), '3');
      expect(_saved(app, 'milk').quantity, 3);

      await tapAndSettle(tester, find.byTooltip('Menge verringern'));
      expect(_sheetQuantity(tester), '2');
      expect(_saved(app, 'milk').quantity, 2);
    });

    testWidgets('the sheet shows the note of the entry', (tester) async {
      await pumpShoppingPage(tester, items: [entry('flour', note: '500 g')]);
      await longPressAndSettle(tester, tileOf('flour'));

      expect(
        plainWords(
          tester.widget<Text>(find.byKey(ShoppingListPageKeys.sheetNote)).data!,
        ),
        '500 g',
      );
    });

    testWidgets('the remove button takes the entry off the list and closes', (
      tester,
    ) async {
      final app = await pumpShoppingPage(
        tester,
        items: [entry('milk'), entry('eggs')],
      );
      await longPressAndSettle(tester, tileOf('milk'));

      await tapAndSettle(
        tester,
        find.byKey(ShoppingListPageKeys.sheetRemoveButton),
      );
      await tapAndSettle(tester, find.byKey(AppChoiceSheet.choiceKey(0)));

      expect(find.byKey(ShoppingListPageKeys.sheetRemoveButton), findsNothing);
      expect(app.repository.savedItems.map((item) => item.id), ['eggs']);
      expect(tileOf('milk'), findsNothing);
    });

    testWidgets('a failed save in the sheet shows the message', (tester) async {
      final app = await pumpShoppingPage(tester, items: [entry('milk')]);
      await longPressAndSettle(tester, tileOf('milk'));
      app.repository.saveAllShouldFail = true;

      await tester.tap(find.byTooltip('Menge erhöhen'));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(
        find.text('Die Einkaufsliste konnte nicht gespeichert werden.'),
        findsOneWidget,
      );
      expect(_sheetQuantity(tester), '1');
    });
  });

  group('layout', () {
    double top(WidgetTester tester, String id) =>
        tester.getTopLeft(tileOf(id)).dy;

    testWidgets('three tiles share a row at normal text size', (tester) async {
      _screen(tester, const Size(360, 800));
      await pumpShoppingPage(
        tester,
        items: [entry('a'), entry('b'), entry('c'), entry('d')],
      );

      expect(top(tester, 'b'), top(tester, 'a'));
      expect(top(tester, 'c'), top(tester, 'a'));
      expect(top(tester, 'd'), greaterThan(top(tester, 'a')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('two tiles share a row at large text size', (tester) async {
      _screen(tester, const Size(360, 800));
      await pumpShoppingPage(
        tester,
        wrap: _scaled(2),
        items: [entry('a'), entry('b'), entry('c'), entry('d')],
      );

      expect(top(tester, 'b'), top(tester, 'a'));
      expect(top(tester, 'c'), greaterThan(top(tester, 'a')));
      expect(top(tester, 'd'), top(tester, 'c'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a narrow screen uses two tiles per row', (tester) async {
      _screen(tester, const Size(320, 800));
      await pumpShoppingPage(
        tester,
        items: [entry('a'), entry('b'), entry('c')],
      );

      expect(top(tester, 'b'), top(tester, 'a'));
      expect(top(tester, 'c'), greaterThan(top(tester, 'a')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a long name and brand do not overflow at large text', (
      tester,
    ) async {
      const longName = 'Vollkornbrot mit Sonnenblumenkernen und Kürbiskernen';
      _screen(tester, const Size(360, 800));
      await pumpShoppingPage(
        tester,
        wrap: _scaled(2),
        items: [
          entry(longName, brand: 'Die sehr lange Bäckerei Marke', quantity: 12),
          entry('milk', quantity: 2),
          entry('eggs', isDone: true, quantity: 24),
        ],
      );

      expect(tester.takeException(), isNull);
      expect(tileOf(longName), findsOneWidget);
      await tester.dragUntilVisible(
        cartChipOf('eggs'),
        find.byType(CustomScrollView).first,
        const Offset(0, -200),
      );
      expect(cartChipOf('eggs'), findsOneWidget);
    });
  });
}
