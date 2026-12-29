import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/product_search_hub/application/product_search_row.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_row_tile.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../../support/prepared_meal_test_data.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'p13_pick_fixtures.dart';
import 'vorbereiten_harness.dart';

export 'p13_pick_fixtures.dart';

// The window "Welches nimmst du?" (P11, P13 to P27, P32), built from the
// widgets of the new search (#940).
// no skip any more; [needsSearch940] stays `null` for older files.

/// Why the tests of the window are off; `null` since #940 is in.
const String? needsSearch940 = null;

// The window is built from the widgets of the search (#940), so it reuses
// their keys; the rest are the window's own.

/// The sheet itself, the widget that holds grip, field and list.
const pickSheetKey = ValueKey<String>('kochmodus-pick-sheet');

/// The grip at the top of the sheet.
const pickGripKey = ValueKey<String>('kochmodus-pick-grip');

/// The scroll view that holds the list under the field.
const pickListKey = ValueKey<String>('kochmodus-pick-list');

/// The control at the right of "Alles im Vorrat".
const pickSortKey = ValueKey<String>('kochmodus-pick-sort');

/// The one place where errors and the offline text of the sheet stand.
const pickMessageKey = ValueKey<String>('kochmodus-pick-message');

/// The page "Mit KI schätzen" that opens from the sheet.
const pickAiPageKey = ValueKey<String>('kochmodus-pick-ai-page');

/// The text field of the search (`ProductSearchHubTopBar`).
const pickFieldKey = Key('product_search_hub_search_field');

/// The "x" in the field that empties it.
const pickClearKey = Key('product_search_hub_search_clear_button');

/// The scan button beside the field.
const pickScanKey = Key('product_search_hub_search_barcode_action');

/// "Mit KI schätzen" (`ProductSearchHubSearchActions`).
const pickAiKey = Key('product_search_hub_search_ai_action');

/// "Selbst eintragen" (`ProductSearchHubSearchActions`).
const pickOwnKey = Key('product_search_hub_search_create_own_action');

Finder _rowWhere(bool Function(ProductSearchRow row) test) =>
    find.byWidgetPredicate(
      (widget) => widget is ProductSearchRowTile && test(widget.row),
      description: 'a search row',
    );

/// The row of the Vorrat food [itemId]: a `ProductSearchRowTile` whose row
/// has an own-pack source holding that item.
Finder pickOwn(String itemId) => _rowWhere(
  (row) => switch (row.source) {
    ProductSearchOwnPackSource(:final packs) => packs.any(
      (item) => item.id == itemId,
    ),
    _ => false,
  },
);

/// The row (or the card) of the plain food [id] of the server.
Finder pickPlain(String id) => _rowWhere(
  (row) => switch (row.source) {
    ProductSearchGenericSource(:final food) => food.id == id,
    _ => false,
  },
);

/// The row of the brand hit with the code [id].
Finder pickBrand(String id) => _rowWhere(
  (row) => switch (row.source) {
    ProductSearchHitSource(:final hit) => hit.code == id,
    _ => false,
  },
);

/// The column "F", "KH" or "E" (the [label]) of the row [row], one text
/// such as "KH 77".
Finder macroColumn(Finder row, String label) => find.descendant(
  of: row,
  matching: find.byWidgetPredicate((widget) {
    if (widget is! Text) return false;
    final text = widget.textSpan?.toPlainText() ?? widget.data ?? '';
    return RegExp('^$label\\s').hasMatch(text);
  }, description: 'the column $label'),
);

/// The kcal bar of the picture of [row] ("350 kcal").
Finder kcalBar(Finder row) =>
    find.descendant(of: row, matching: find.byKey(AppKcalPicture.barKey));

/// "Vorbereiten" of the recipe `t1` in German with the window ready to open.
class PickWindow {
  new _(this.tester, this.harness);

  /// Opens the page: the cooking [run] is stored first, its lines are the
  /// recipe's. [stock] fills the Vorrat, [others] are cookings of the
  /// household that hold from it.
  static Future<PickWindow> open(
    WidgetTester tester, {
    required CookRun run,
    List<InventoryItem> stock = const [],
    List<CookRun> others = const [],
    List<String> cookedMeals = const [],
    PickSeams seams = const PickSeams(),
    double textScale = 1,
    ThemeData? theme,
    double width = 360,
  }) async {
    final harness = await KochmodusCookingHarness.open();
    harness.extraOverrides = pickSearchOverrides(seams);
    addRecipe(
      harness,
      kochmodusRecipe(ingredients: [for (final line in run.lines) line.text]),
    );
    await harness.stock(tester, stock);
    for (final other in others) {
      await harness.store(tester, other);
    }
    await harness.store(tester, run);
    if (cookedMeals.isNotEmpty) {
      // A cooking that ended: its meals stand in the Vorrat of the household.
      final ended = buildCookRun(id: 'recipe-t9', recipeId: 't9');
      await harness.store(tester, ended);
      await tester.runAsync(
        () => harness.cook.meals.addCookedMeals(
          meals: [
            for (final name in cookedMeals)
              preparedMealTestData(id: 'meal-$name', name: name),
          ],
          changes: const [],
          deleteItemIds: const [],
          happenedAt: kochmodusTestStart,
          endedRun: ended,
        ),
      );
    }
    tester.view.physicalSize = Size(width, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      harness.app(
        locale: const Locale('de'),
        textScale: textScale == 1 ? null : textScale,
        theme: theme,
      ),
    );
    await tester.pump();
    unawaited(harness.router.push<void>(AppRoutes.homeCookPath('t1')));
    await harness.idle(tester);
    return PickWindow._(tester, harness);
  }

  /// The widget tester.
  final WidgetTester tester;

  /// The household and the app.
  final KochmodusCookingHarness harness;

  /// The card that asks for the open line.
  Finder get card => find.byKey(KochmodusAssignStep.cardKey);

  /// The row of the line [id] on the page.
  Finder row(String id) => find.byKey(KochmodusIngredientRow.rowKey(id));

  /// The sheet "Welches nimmst du?".
  Finder get sheet => find.byKey(pickSheetKey);

  /// The search field of the sheet.
  Finder get field => find.byKey(pickFieldKey);

  /// The search field as a widget, whether the key sits on it or above it.
  TextField get fieldWidget {
    final found = tester.widget(field);
    return found is TextField
        ? found
        : tester.widget<TextField>(
            find.descendant(of: field, matching: find.byType(TextField)).first,
          );
  }

  /// The Vorrat row of [id] in the sheet.
  Finder pickRow(String id) => pickOwn(id);

  /// Amount and name of the row of the line [lineId] ("500 g Rinderhack"); the
  /// amount stands at the right of the name (P48).
  String title(String lineId) => [
    for (final part in ['amount', 'name'])
      ...textsOf(find.byKey(Key('ingredient_${part}_assign-$lineId'))),
  ].join(' ');

  /// Every text under [of], as the user reads it, one string per text.
  List<String> textsOf(Finder of) => [
    for (final rich in tester.widgetList<RichText>(
      find.descendant(of: of, matching: find.byType(RichText)),
    ))
      rich.text.toPlainText().replaceAll(RegExp(r'\s+'), ' ').trim(),
  ];

  /// All texts under [of] as one string.
  String flat(Finder of) => textsOf(of).join(' ');

  /// The text of the sheet.
  String get sheetText => flat(sheet);

  /// The whole screen as one string.
  String get screen => flat(find.byType(MaterialApp));

  /// Taps [target] and lets writes and streams land.
  Future<void> tap(Finder target) async {
    await tester.tap(target.first);
    await harness.idle(tester);
  }

  /// Taps [text] on the card (it asks for the open line).
  Future<void> tapCard(String text) => tap(
    find.descendant(
      of: card,
      // The texts hold no-break spaces (K20), the tests write plain ones.
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.data ?? widget.textSpan?.toPlainText() ?? '').replaceAll(
                  RegExp(r'\s+'),
                  ' ',
                ) ==
                text,
        description: 'the text "$text"',
      ),
    ),
  );

  /// Taps the row of [lineId], then [action] in its sheet.
  Future<void> tapRowAction(String lineId, String action) async {
    await tap(row(lineId));
    await tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(action),
      ),
    );
  }

  /// Types [text] into the field and waits for the hits.
  Future<void> type(String text) async {
    await tester.enterText(field, text);
    await harness.idle(tester);
  }

  /// The cooking as stored.
  Future<CookRun> stored() => harness.storedRun(tester, vorbereitenRunId);

  /// The line [id] as stored.
  Future<CookRunLine> line(String id) async => (await stored()).lineOf(id)!;

  /// The top edge of the first text in the sheet that contains each of
  /// [texts], in the order given; fails when one is missing.
  List<double> tops(List<String> texts) => [
    for (final text in texts)
      tester
          .getTopLeft(
            find
                .descendant(of: sheet, matching: find.textContaining(text))
                .first,
          )
          .dy,
  ];
}
