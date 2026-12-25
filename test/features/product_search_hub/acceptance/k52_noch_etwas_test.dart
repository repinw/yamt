// K52 (round 5, A3, K13, K55): "Noch etwas" on the first food that has no
// plus. While nothing is collected, the page after "Mit KI schätzen", the
// page after "Selbst eintragen" and "Erstellen", and the page of a hit that
// was completed in the form get a second, quiet button "Noch etwas" at the
// left of the main button. It puts the food (amount, day and meal of the
// page) into the collection, closes the pages back to the search, and the
// search shows the bar with count 1. Nothing is in the diary or the Vorrat
// yet. While something is collected, on a page of a row that has a plus, and
// in the ways in without collecting there is no "Noch etwas".
//
// The button is found by its text; "Noch etwas?" is the hint of the search
// field and is another text.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart'
    show EditableText, FocusManager, Key, Size, TextStyle;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_chip.dart';
import 'package:yamt/features/product_search_hub/data/food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/data/product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/product_ai_search_page.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'k55_support.dart';
import 'r3_rows_helpers.dart';
import 'replace_sheet_support.dart' show openReplace;
import 'rueckfrage_harness_editor.dart' show FakePhotos;
import 'search_hub_scenario.dart';

/// An AI that estimates "Gemischter Salat", 250 g, 170 kcal (68 per 100 g).
class _SaladEstimates implements FoodEstimateRepository {
  const new();

  @override
  Future<List<FoodEstimatePhoto>> loadPhotos({
    required bool fromCamera,
  }) async => const [];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async => const FoodEstimate(
    name: 'Gemischter Salat',
    portionGrams: 250,
    kcalLean: 150,
    kcalRich: 190,
    per100: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 68,
      per100Fat: 3,
      per100SaturatedFat: 0.5,
      per100Carbs: 7,
      per100Sugar: 3,
      per100Fiber: 2,
      per100Protein: 2,
      per100Salt: 0.3,
    ),
    ingredients: [FoodEstimateIngredient(name: 'Salat', grams: 250, kcal: 170)],
  );
}

final Finder _more = find.text('Noch etwas');
const _amountKey = Key('eat_page_amount_field');

Future<CollectApp> _openEssen(WidgetTester tester) => openCollecting(
  tester,
  essen,
  hits: appleAndRice(),
  moreOverrides: [
    foodEstimateRepositoryProvider.overrideWithValue(const _SaladEstimates()),
    // Without it the real repository runs and a snackbar "not saved" covers
    // the plus of the next row.
    productPhotoRepositoryProvider.overrideWithValue(FakePhotos()),
  ],
);

Future<CollectApp> _openVorrat(WidgetTester tester) => openCollecting(
  tester,
  ways['Vorrat']!,
  hits: appleAndRice(),
  moreOverrides: [
    foodEstimateRepositoryProvider.overrideWithValue(const _SaladEstimates()),
    productPhotoRepositoryProvider.overrideWithValue(FakePhotos()),
  ],
);

const _mainKey = Key('inventory_item_amount_dialog_confirm_button');

/// Opens a way in with the app's theme, on a phone [width] dp wide, so that
/// labels measure as on the phone.
Future<CollectApp> _openOnPhone(
  WidgetTester tester,
  ProductSearchHubRouteArgs args,
  double width,
) => openCollecting(
  tester,
  args,
  hits: appleAndRice(),
  theme: AppTheme.dark(),
  width: width,
  moreOverrides: [
    foodEstimateRepositoryProvider.overrideWithValue(const _SaladEstimates()),
    productPhotoRepositoryProvider.overrideWithValue(FakePhotos()),
  ],
);

final Finder _kcalTag = find.descendant(
  of: find.byKey(_mainKey),
  matching: find.textContaining('kcal'),
);

/// Expects [label] in the middle of the main button with [key].
void _expectCentred(WidgetTester tester, String label, {Key key = _mainKey}) {
  final main = find.descendant(of: find.byKey(key), matching: find.text(label));
  expect(
    tester.getCenter(main).dx,
    closeTo(tester.getCenter(find.byKey(key)).dx, 0.5),
    reason: '"$label" in the middle of its button',
  );
}

/// Expects the main button [label] with no kcal tag, in the middle, in full
/// size and as large as "Noch etwas". A shrunk label keeps its laid out size
/// and is only painted smaller, so the shown height says whether it shrank.
void _expectFullSizeWithoutTag(WidgetTester tester, String label) {
  final main = find.descendant(
    of: find.byKey(_mainKey),
    matching: find.text(label),
  );
  expect(_kcalTag, findsNothing, reason: 'no kcal tag beside three buttons');
  _expectCentred(tester, label);
  expect(
    tester.getRect(main).height,
    closeTo(tester.getSize(main).height, 0.1),
    reason: '"$label" in full size',
  );
  expect(
    tester.getRect(main).height,
    closeTo(tester.getRect(_more).height, 0.1),
    reason: '"$label" as large as "Noch etwas"',
  );
  expect(tester.takeException(), isNull, reason: 'no overflow');
}

const _rememberPortion = '+ diese Menge als Portion merken';

TextStyle? _styleOf(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(text).text.style;

Future<void> _tapMore(WidgetTester tester) async {
  expect(_more, findsOneWidget, reason: 'the button "Noch etwas"');
  await tester.tap(_more);
  await settle(tester);
}

void _expectBackAtTheSearch() {
  expect(_more, findsNothing, reason: 'the page is closed');
  expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'the search');
  expect(find.byKey(_amountKey), findsNothing, reason: 'no page of a food');
}

String _amountText(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(_amountKey),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

bool _searchFieldFocused(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(searchFieldKey),
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasFocus;

final Finder _reanalyze = find.text('Neu analysieren');

/// Expects "Neu analysieren" in the content, behind the choice "mager",
/// "normal", "reichhaltig" (on its line, or wrapped right below it), and not
/// among the buttons at the bottom, whose main button is [mainButton].
Future<void> _expectReanalyzeInContent(
  WidgetTester tester,
  Finder mainButton,
) async {
  expect(_reanalyze, findsOneWidget, reason: 'one "Neu analysieren"');
  // It stands in the content, which may reach below the edge.
  await tester.ensureVisible(_reanalyze);
  await tester.pump();
  final neu = tester.getRect(_reanalyze);
  final choice = tester.getRect(find.text('reichhaltig'));
  final main = tester.getRect(mainButton.first);
  expect(neu.top, lessThan(main.top), reason: 'above the bottom buttons');
  expect(
    (neu.center.dy - main.center.dy).abs(),
    greaterThan(24),
    reason: 'not on the line of the bottom buttons',
  );
  final onTheLine = (neu.center.dy - choice.center.dy).abs() < 12;
  if (onTheLine) {
    expect(neu.left, greaterThan(choice.right), reason: 'behind the choice');
  } else {
    expect(neu.top, greaterThanOrEqualTo(choice.bottom - 4), reason: 'below');
    expect(neu.top - choice.bottom, lessThan(40), reason: 'right below it');
  }
}

Future<void> _expectReanalyzeOpensTheInput(WidgetTester tester) async {
  await tester.ensureVisible(_reanalyze);
  await tester.tap(_reanalyze);
  await settle(tester);
  final field = find.byKey(ManualProductAiSearchPage.descriptionKey);
  expect(field, findsOneWidget, reason: 'the AI input opens again');
  expect(
    tester
        .widget<EditableText>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        )
        .controller
        .text,
    'Nudeln mit Pesto',
    reason: 'with its text',
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 384.0]) {
    searchTest('K52 (three buttons): Essen, the page after "Selbst '
        'eintragen", ${width.round()} dp: "Ins Tagebuch" in full size, no '
        'kcal tag', (tester) async {
      await _openOnPhone(tester, essen, width);
      await enterOwnFood(tester, 'Testbrot');

      expect(
        find.byKey(const Key('eat_page_store_button')),
        findsOneWidget,
        reason: 'three buttons: the Vorrat icon is the third',
      );
      _expectFullSizeWithoutTag(tester, 'Ins Tagebuch');
    });

    searchTest('K52 (three buttons): Vorrat that offers to eat, the AI page, '
        '${width.round()} dp: "In Vorrat" in full size, no kcal tag', (
      tester,
    ) async {
      await _openOnPhone(
        tester,
        const ProductSearchHubRouteArgs.inventory(offersEatInstead: true),
        width,
      );
      await askTheAi(tester);

      expect(
        find.byKey(const Key('eat_page_diary_button')),
        findsOneWidget,
        reason: 'three buttons: the diary icon is the third',
      );
      _expectFullSizeWithoutTag(tester, 'In Vorrat');
    });

    searchTest('K52 (three buttons): two buttons keep the kcal tag, '
        '${width.round()} dp', (tester) async {
      await _openOnPhone(tester, essen, width);
      await askTheAi(tester);

      expect(_more, findsOneWidget, reason: 'two buttons');
      expect(
        find.descendant(
          of: find.byKey(_mainKey),
          matching: find.text('170 kcal'),
        ),
        findsOneWidget,
      );
    });
  }

  for (final width in [360.0, 384.0]) {
    for (final (way, args) in [
      ('two buttons', ways['Vorrat']!),
      (
        'three buttons',
        const ProductSearchHubRouteArgs.inventory(offersEatInstead: true),
      ),
    ]) {
      searchTest('K52 (no tag): Vorrat, the page after "Selbst eintragen", '
          '$way, ${width.round()} dp: "In Vorrat (1 Packung)" in the '
          'middle', (tester) async {
        await _openOnPhone(tester, args, width);
        await enterOwnFood(tester, 'Testbrot');

        const key = InventoryStockAddPage.confirmKey;
        expect(
          find.descendant(
            of: find.byKey(key),
            matching: find.textContaining('kcal'),
          ),
          findsNothing,
        );
        _expectCentred(tester, 'In Vorrat (1 Packung)', key: key);
        expect(tester.takeException(), isNull, reason: 'no overflow');
      });
    }
  }

  searchTest('K52 (Neu analysieren, look): wrapped to its own line it starts '
      'at the left edge of "mager", styled as "+ diese Menge als Portion '
      'merken", with a tap target of 48 dp', (tester) async {
    await _openOnPhone(tester, essen, 360);
    await askTheAi(tester);
    await tester.ensureVisible(_reanalyze);
    await tester.pump();

    final chip = tester.getRect(find.widgetWithText(EatChip, 'mager'));
    final link = tester.getRect(_reanalyze);
    expect(link.top, greaterThanOrEqualTo(chip.bottom - 4), reason: 'wrapped');
    expect(link.left, closeTo(chip.left, 0.5), reason: 'flush with "mager"');
    expect(
      link.left,
      closeTo(tester.getRect(find.text(_rememberPortion)).left, 0.5),
      reason: 'flush with the other text link',
    );
    expect(
      _styleOf(tester, _reanalyze),
      _styleOf(tester, find.text(_rememberPortion)),
    );
    final button = find.ancestor(
      of: _reanalyze,
      matching: find.byKey(
        const Key('inventory_item_amount_dialog_add_more_button'),
      ),
    );
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
  });

  searchTest('K52 (Neu analysieren, look): where there is room it stays on '
      'the line of the choice', (tester) async {
    await _openOnPhone(tester, essen, 600);
    await askTheAi(tester);
    await tester.ensureVisible(_reanalyze);
    await tester.pump();

    final last = tester.getRect(find.widgetWithText(EatChip, 'reichhaltig'));
    final link = tester.getRect(_reanalyze);
    expect(link.center.dy, closeTo(last.center.dy, 12), reason: 'one line');
    expect(link.left, greaterThan(last.right), reason: 'behind the choice');
  });

  searchTest('K52 (A3): Essen, nothing collected, the AI page: "Noch etwas" '
      'stands at the left of "Ins Tagebuch", "Planen" stays', (tester) async {
    await _openEssen(tester);
    await askTheAi(tester);

    expect(_more, findsOneWidget);
    expect(
      find.byKey(const Key('eat_page_more_button')),
      findsOneWidget,
      reason: 'the key of the button (for the integration test)',
    );
    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(find.text('Planen'), findsOneWidget);
    expect(find.text('Hinzufügen'), findsNothing);
    final more = tester.getCenter(_more);
    final main = tester.getCenter(find.text('Ins Tagebuch'));
    expect(more.dx, lessThan(main.dx), reason: 'at the left of the main');
    expect(more.dy, closeTo(main.dy, 8), reason: 'on one line');
  });

  searchTest('K52 (A3): Essen, the AI page, "Noch etwas": back at the search '
      'with the bar, count 1, "Gemischter Salat, 250 g", "170 kcal", '
      '"Ins Tagebuch"; nothing in the diary yet', (tester) async {
    final app = await _openEssen(tester);
    await askTheAi(tester);
    await _tapMore(tester);

    _expectBackAtTheSearch();
    expect(barOf(1), findsWidgets, reason: 'the bar holds one food');
    // S89: the bar cuts a long name with "…", the amount stays.
    expect(find.textContaining(keepTogether('250 g')), findsOneWidget);
    expect(find.text('170 kcal'), findsOneWidget);
    expect(find.text('Ins Tagebuch'), findsOneWidget, reason: 'in the bar');
    expect(app.diary.entries, isEmpty, reason: 'nothing saved by itself');
    expect(app.vorrat.items, isEmpty);
  });

  searchTest('K52 (A3): Essen, after "Noch etwas" the plus on "Apfel": '
      'count 2; "Ins Tagebuch" saves both', (tester) async {
    final app = await _openEssen(tester);
    await askTheAi(tester);
    await _tapMore(tester);
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');

    expect(barOf(2), findsWidgets, reason: 'Gemischter Salat and Apfel');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries.map((entry) => entry.name), [
      'Gemischter Salat',
      'Apfel',
    ]);
  });

  searchTest('K52 (A3): Essen, the AI page with "Abendessen" chosen on it, '
      '"Noch etwas": the diary entry has that meal', (tester) async {
    final app = await _openEssen(tester);
    await askTheAi(tester);
    await pickMeal(tester, MealType.dinner);
    await _tapMore(tester);
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, hasLength(1));
    expect(app.diary.entries.single.mealType, MealType.dinner);
  });

  for (final open in [true, false]) {
    searchTest('K52 (A3, K13): keyboard ${open ? 'open' : 'closed'} before, '
        'the AI page, "Noch etwas": the search field '
        '${open ? 'has' : 'has not'} the focus', (tester) async {
      await _openEssen(tester);
      if (open) {
        await tester.showKeyboard(find.byKey(searchFieldKey));
      } else {
        FocusManager.instance.primaryFocus?.unfocus();
      }
      await tester.pump();
      expect(_searchFieldFocused(tester), open, reason: 'before');

      await askTheAi(tester);
      await _tapMore(tester);

      expect(barOf(1), findsWidgets);
      expect(_searchFieldFocused(tester), open, reason: 'after');
    });
  }

  searchTest('K52 (A3): Essen, "Selbst eintragen", "Erstellen", 75 g typed on '
      'the page, "Noch etwas": the bar, count 1, "Testbrot, 75 g"', (
    tester,
  ) async {
    final app = await _openEssen(tester);
    await enterOwnFood(tester, 'Testbrot');
    expect(_more, findsOneWidget, reason: 'on the page of the new food');
    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(find.text('Planen'), findsOneWidget);
    await tester.enterText(find.byKey(_amountKey), '75');
    await tester.pump(const Duration(milliseconds: 200));
    expect(_amountText(tester), '75');
    await _tapMore(tester);

    _expectBackAtTheSearch();
    expect(barOf(1), findsWidgets);
    expect(find.text(barText('Testbrot', '75 g')), findsOneWidget);
    expect(app.diary.entries, isEmpty);

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((entry) => entry.name), ['Testbrot']);
  });

  searchTest('K52 (A3, K55): Essen, the hit "Energydrink" without values '
      'completed in the form and "Erstellen": "Noch etwas" puts it into the '
      'collection, count 1', (tester) async {
    final app = await openCollecting(tester, essen, hits: energyHits());
    await openEnergyForm(tester);
    await fillEnergyValues(tester);
    await tester.tap(find.byKey(formSaveKey));
    await settle(tester);
    expect(find.byKey(_amountKey), findsOneWidget, reason: 'its page');
    expect(_more, findsOneWidget);
    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(find.text('Planen'), findsOneWidget);
    final amount = _amountText(tester);

    await _tapMore(tester);

    _expectBackAtTheSearch();
    expect(barOf(1), findsWidgets, reason: 'count 1');
    expect(
      find.textContaining('Bullo, ${keepTogether(amount)}'),
      findsOneWidget,
      reason:
          'S89: the bar names the row (the brand) with the page amount; '
          'the unit of the page is the first one the form offers',
    );
    expect(app.diary.entries, isEmpty);
  });

  searchTest('K52 (A3): Essen, "Ins Tagebuch" on the AI page still enters '
      'the food at once', (tester) async {
    final app = await _openEssen(tester);
    await askTheAi(tester);
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries.map((entry) => entry.name), ['Gemischter Salat']);
    expect(barOf(1), findsNothing, reason: 'no collection');
  });

  searchTest('K52 (A3): Vorrat, nothing collected, the AI page: "Noch etwas" '
      'and the main button; "Noch etwas": count 1, the Vorrat unchanged', (
    tester,
  ) async {
    final app = await _openVorrat(tester);
    await askTheAi(tester);
    expect(_more, findsOneWidget);
    expect(find.textContaining('In Vorrat'), findsOneWidget);
    await _tapMore(tester);

    _expectBackAtTheSearch();
    expect(barOf(1), findsWidgets);
    expect(app.vorrat.items, isEmpty, reason: 'not in the Vorrat yet');

    await openList(tester, 1);
    expect(find.text('Gemischter Salat'), findsOneWidget);
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    expect(
      app.vorrat.items.map((item) => item.name),
      contains('Gemischter Salat'),
    );
  });

  searchTest('K52 (A3): Vorrat, "Selbst eintragen", "Erstellen", 2 packs '
      'chosen on the page, "Noch etwas": count 1 with "2 Packungen"', (
    tester,
  ) async {
    final app = await _openVorrat(tester);
    await enterOwnFood(tester, 'Testbrot');
    expect(_more, findsOneWidget);
    await tester.tap(find.byKey(const Key('inventory_stock_add_increase')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('In Vorrat (2 Packungen)'), findsOneWidget);
    await _tapMore(tester);

    _expectBackAtTheSearch();
    expect(barOf(1), findsWidgets);
    expect(app.vorrat.items, isEmpty, reason: 'not in the Vorrat yet');
    await openList(tester, 1);
    expect(find.text('Testbrot'), findsOneWidget);
    expect(find.text('2 Packungen'), findsOneWidget);
  });

  // The same locks and hints as the main button (K52): an emptied amount
  // says "Bitte gültige Zahlen eingeben." and nothing joins.
  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K52 (A3): $way, the AI page with an emptied amount: "Noch '
        'etwas" gives the hint of the main button and collects nothing', (
      tester,
    ) async {
      final app = way == 'Essen'
          ? await _openEssen(tester)
          : await _openVorrat(tester);
      await askTheAi(tester);
      await tester.enterText(find.byKey(_amountKey), '');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(_more);
      await settle(tester);

      expect(
        find.text('Bitte gültige Zahlen eingeben.'),
        findsOneWidget,
        reason: 'the hint of the main button',
      );
      expect(_more, findsOneWidget, reason: 'the page stays');
      expect(barOf(1), findsNothing, reason: 'nothing collected');
      expect(app.diary.entries, isEmpty);
    });
  }

  // Where there is no "Noch etwas".
  searchTest('K52 (A3): Essen, Apfel collected, the AI page has "Hinzufügen" '
      'only: no "Noch etwas", no "Planen"', (tester) async {
    await _openEssen(tester);
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await askTheAi(tester);

    expect(find.text('Hinzufügen'), findsOneWidget);
    expect(_more, findsNothing);
    expect(find.text('Planen'), findsNothing);
  });

  searchTest('K52 (A3): Essen, Apfel collected, the page after "Selbst '
      'eintragen" has no "Noch etwas"', (tester) async {
    await _openEssen(tester);
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await enterOwnFood(tester, 'Testbrot');

    expect(find.text('Hinzufügen'), findsOneWidget);
    expect(_more, findsNothing);
  });

  searchTest('K52 (A3): Essen, nothing collected, a tap on the row "Apfel" '
      '(it has a plus): "Ins Tagebuch" and "Planen", no "Noch etwas"', (
    tester,
  ) async {
    await _openEssen(tester);
    await typeSearch(tester, 'Apfel');
    await tester.tap(
      find
          .descendant(of: rowWith('Vergro'), matching: find.text('Vergro'))
          .first,
    );
    await settle(tester);

    expect(find.byKey(_amountKey), findsOneWidget, reason: 'its page');
    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(find.text('Planen'), findsOneWidget);
    expect(_more, findsNothing);
  });

  for (final width in [360.0, 384.0]) {
    searchTest('K52 (A3, look): the page of a new food, ${width.round()} dp, '
        'text size 1.0: "Noch etwas" and "Ins Tagebuch" on one line, '
        'nothing cut', (tester) async {
      await _openEssen(tester);
      await enterOwnFood(tester, 'Testbrot');
      _resize(tester, width: width);
      await tester.pump(const Duration(milliseconds: 300));

      final more = tester.getRect(_more);
      final main = tester.getRect(find.text('Ins Tagebuch'));
      expect(more.center.dy, closeTo(main.center.dy, 8), reason: 'one line');
      expect(more.right, lessThan(main.left), reason: 'side by side');
      expect(more.left, greaterThanOrEqualTo(0));
      expect(main.right, lessThanOrEqualTo(width));
      expect(tester.takeException(), isNull, reason: 'no overflow');
    });
  }

  searchTest('K52 (A3, look): the page of a new food at text size 2.0 on '
      '360 dp: no overflow, both buttons still there', (tester) async {
    await _openEssen(tester);
    await enterOwnFood(tester, 'Testbrot');
    _resize(tester, width: 360, textScale: 2);
    await tester.pump(const Duration(milliseconds: 300));

    expect(_more, findsOneWidget);
    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'no overflow');
  });

  // "Neu analysieren" moves into the content, in every way in.
  searchTest('K52 (Neu analysieren): Essen, nothing collected: not among the '
      'bottom buttons, behind "mager, normal, reichhaltig"; a tap opens '
      'the AI input with its text', (tester) async {
    await _openEssen(tester);
    await askTheAi(tester);

    await _expectReanalyzeInContent(tester, find.text('Ins Tagebuch'));
    await _expectReanalyzeOpensTheInput(tester);
  });

  searchTest('K52 (Neu analysieren): Essen, Apfel collected: the same place, '
      'the bottom has "Hinzufügen"', (tester) async {
    await _openEssen(tester);
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await askTheAi(tester);

    await _expectReanalyzeInContent(tester, find.text('Hinzufügen'));
    await _expectReanalyzeOpensTheInput(tester);
  });

  searchTest('K52 (Neu analysieren): Vorrat: the same place', (tester) async {
    await _openVorrat(tester);
    await askTheAi(tester);

    await _expectReanalyzeInContent(tester, find.textContaining('In Vorrat'));
    await _expectReanalyzeOpensTheInput(tester);
  });

  searchTest('K52 (Neu analysieren): "Produkt ersetzen": the same place, the '
      'bottom has "Ersetzen"', (tester) async {
    await openReplace(
      tester,
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const _SaladEstimates(),
        ),
      ],
    );
    await askTheAi(tester);

    await _expectReanalyzeInContent(tester, find.text('Ersetzen'));
    await _expectReanalyzeOpensTheInput(tester);
  });

  searchTest('K52 (Neu analysieren): Beleg: the same place, the main button '
      'as today', (tester) async {
    await openCollecting(
      tester,
      beleg('NUDELN'),
      hits: appleAndRice(),
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const _SaladEstimates(),
        ),
      ],
    );
    await askTheAi(tester);

    expect(_reanalyze, findsOneWidget);
    expect(find.text('Noch etwas'), findsNothing, reason: 'none in Beleg');
    await _expectReanalyzeInContent(tester, find.textContaining('In Vorrat'));
  });

  for (final width in [360.0, 384.0]) {
    searchTest('K52 (Neu analysieren, look): the AI page, ${width.round()} dp, '
        'text size 1.0: "Neu analysieren" on one line, nothing cut', (
      tester,
    ) async {
      await _openEssen(tester);
      await askTheAi(tester);
      _resize(tester, width: width);
      await tester.pump(const Duration(milliseconds: 300));

      final rect = tester.getRect(_reanalyze);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(width));
      expect(rect.height, lessThan(30), reason: 'one line');
      expect(
        tester.renderObject<RenderParagraph>(_reanalyze).didExceedMaxLines,
        isFalse,
        reason: 'nothing cut',
      );
      expect(tester.takeException(), isNull, reason: 'no overflow');
    });
  }

  searchTest('K52 (Neu analysieren, look): the AI page at text size 2.0 on '
      '360 dp: no overflow, "Neu analysieren" still there', (tester) async {
    await _openEssen(tester);
    await askTheAi(tester);
    _resize(tester, width: 360, textScale: 2);
    await tester.pump(const Duration(milliseconds: 300));

    expect(_reanalyze, findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'no overflow');
  });

  searchTest('K52 (Vorrat, AI page): grams instead of packs: the amount is '
      'grams, no counter of packs; "Noch etwas" brings "Gemischter Salat" '
      'with 400 g into the list', (tester) async {
    await _openVorrat(tester);
    await askTheAi(tester);

    expect(
      find.byKey(const Key('eat_page_package_increase')),
      findsNothing,
      reason: 'no packs on the AI page',
    );
    expect(find.textContaining('Packung'), findsNothing);
    await tester.enterText(find.byKey(_amountKey), '400');
    await tester.pump(const Duration(milliseconds: 200));
    await _tapMore(tester);

    await openList(tester, 1);
    expect(find.text('Gemischter Salat'), findsOneWidget);
    expect(find.text('400 g'), findsOneWidget);
    expect(find.textContaining('Packung'), findsNothing);
  });
}

/// Makes the screen [width] dp wide and the text [textScale] times as big,
/// after a page opened.
void _resize(
  WidgetTester tester, {
  required double width,
  double textScale = 1,
}) {
  tester.view.physicalSize = Size(width * 3, 900 * 3);
  addTearDown(tester.view.resetPhysicalSize);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
}
