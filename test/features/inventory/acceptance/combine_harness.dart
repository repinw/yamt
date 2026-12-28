import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/keyboard_back_scope.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_combine_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_page.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_hub_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart'
    show eatPortionNames;
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/auth_user_data_key_session.dart';

// The kitchen of "Mit anderem Lebensmittel kombinieren" (Kombinieren), as
// the acceptance tests of K149 and K158 to K155 need it: the item hub of
// "Haferflocken" with the picked foods "Reis" and "Linsen", in German.

/// Key of the button that opens the hub.
const combineOpenKey = Key('combine_acceptance_open');

/// The key of the main button of the hub, "In Tagebuch".
const combineMealToDiaryKey = Key(
  'inventory_item_amount_dialog_add_more_button',
);

/// The foods of the criteria K158: "Reis" 125 g, "Linsen" 80 g.
const combineRiceStock = 250;
const combineLentilStock = 80;

InventoryItem _food(
  String id,
  String name, {
  required int stock,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
}) => InventoryItem.create(
  id: id,
  name: name,
  entryDate: DateTime(2026, 10),
  storeName: 'Store',
  quantity: 1,
  initialAmount: 500,
  currentAmount: stock,
  amountUnit: unit,
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 200,
    per100Protein: 10,
    per100Carbs: 20,
    per100Fat: 5,
  ),
);

/// The app of the Kombinieren tests.
class CombineApp {
  /// Creates it.
  const new(this.container, this.results, {this.startId = 'oats'});

  /// The id of the start food, the food whose page Kombinieren started from.
  final String startId;

  /// The providers of the app.
  final ProviderContainer container;

  /// What the hub closed with, in order.
  final List<InventoryItemHubResult?> results;

  /// The picked foods of the meal now.
  List<InventoryCombinePick> get picks =>
      container.read(inventoryItemCombineControllerProvider(startId));

  /// The amount in the pick of [itemId].
  int amountOf(String itemId) => picks
      .firstWhere((pick) => pick.item.id == itemId)
      .request
      .inventoryAmount;
}

/// Opens the hub of "Haferflocken" with "Reis" (250 g in stock, 125 g in the
/// meal) and "Linsen" (80 g in stock, all of it in the meal).
Future<CombineApp> pumpCombine(
  WidgetTester tester, {
  double? textScale,
  Size? size,
  ThemeData? theme,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
  InventoryItem? start,
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  if (textScale != null) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final results = <InventoryItemHubResult?>[];
  final now = DateTime(2026, 10, 12, 12);
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => now),
      // Signed out: the hub's shopping list and serving reads stay empty.
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
    ],
  );
  addTearDown(container.dispose);
  // [start] is the start food of the K162 tests; without it "Haferflocken".
  final oats = start ?? _food('oats', 'Haferflocken', stock: 500);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        theme: theme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => KeyboardBackScope(child: child!),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                key: combineOpenKey,
                onPressed: () async {
                  results.add(
                    await Navigator.of(context).push<InventoryItemHubResult>(
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (_) => InventoryItemHubPage(
                          item: oats,
                          initialPicks: [
                            _food(
                              'reis',
                              'Reis',
                              stock: combineRiceStock,
                              unit: unit,
                            ),
                            _food(
                              'linsen',
                              'Linsen',
                              stock: combineLentilStock,
                              unit: unit,
                            ),
                          ],
                          onAction: (_, _) async => false,
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(combineOpenKey));
  await tester.pumpAndSettle();
  // "Reis" starts with 125 g, as the criteria say.
  container
      .read(inventoryItemCombineControllerProvider(oats.id).notifier)
      .setAmountText('reis', '125');
  await tester.pumpAndSettle();
  return CombineApp(container, results, startId: oats.id);
}

/// The row of the food [id] ("reis", "linsen").
Finder combineRow(String id) => find.byKey(Key('eat_ingredient_row_$id'));

/// The amount field of the food [id].
Finder combineField(String id) =>
    find.byKey(EatCombineSection.amountFieldKey(id));

/// Opens the row of the food [id] with a tap on its amount, then types each
/// of [states] into its field, one after the other, as the keyboard does.
Future<void> combineType(
  WidgetTester tester,
  String id,
  List<String> states,
) async {
  await combineTap(tester, find.byKey(EatCombineSection.amountKey(id)));
  for (final state in states) {
    tester.testTextInput.enterText(state);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Taps [finder] after scrolling it into view.
Future<void> combineTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The eat page's own controller of the start food [start]: what was entered
/// on its eat page and carried into Kombinieren (K157, K162).
InventoryItemEatSheetController carriedIn(
  WidgetTester tester,
  CombineApp app,
  InventoryItem start,
) {
  final l10n = AppLocalizations.of(
    tester.element(find.byType(InventoryItemHubPage)),
  )!;
  return app.container.read(
    inventoryItemEatSheetControllerProvider(
      item: start,
      names: eatPortionNames(l10n),
    ).notifier,
  );
}
