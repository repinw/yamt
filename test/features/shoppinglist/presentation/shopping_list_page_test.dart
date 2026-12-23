import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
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

String _sheetQuantity(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(ShoppingListPageKeys.sheetQuantity)).data!;

ShoppingListItem _saved(ShoppingAcceptance app, String id) =>
    app.repository.savedItems.singleWhere((item) => item.id == id);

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

  group('entry sheet', () {
    testWidgets('minus is disabled at one', (tester) async {
      final app = await pumpShoppingPage(tester, items: [entry('milk')]);
      await longPressAndSettle(tester, tileOf('milk'));

      final minus = find.bySemanticsLabel('Menge verringern');
      expect(
        tester.getSemantics(minus),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      await tester.tap(minus);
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

      await tapAndSettle(tester, find.bySemanticsLabel('Menge erhöhen'));
      expect(_sheetQuantity(tester), '3');
      expect(_saved(app, 'milk').quantity, 3);

      await tapAndSettle(tester, find.bySemanticsLabel('Menge verringern'));
      expect(_sheetQuantity(tester), '2');
      expect(_saved(app, 'milk').quantity, 2);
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
      await tapDeed(tester);

      expect(find.byKey(ShoppingListPageKeys.sheetRemoveButton), findsNothing);
      expect(app.repository.savedItems.map((item) => item.id), ['eggs']);
      expect(tileOf('milk'), findsNothing);
    });

    testWidgets('a failed save in the sheet shows the message', (tester) async {
      final app = await pumpShoppingPage(tester, items: [entry('milk')]);
      await longPressAndSettle(tester, tileOf('milk'));
      app.repository.saveAllShouldFail = true;

      await tester.tap(find.bySemanticsLabel('Menge erhöhen'));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(
        find.text('Die Einkaufsliste konnte nicht gespeichert werden.'),
        findsOneWidget,
      );
      expect(_sheetQuantity(tester), '1');
    });
  });
}
