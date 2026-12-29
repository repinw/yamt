// Shared setup of the acceptance tests of the Kochbuch page (lib/features/
// cookbook_new/CRITERIA.md, B2, B24 to B37, B38 to B50, R8 to R10, D1, P1 to P4, BI1 to
// BI3). It only drives the app and names the keys the criteria need; the
// expectations live in the test files.
//
// THE KEY CONTRACT for the builder (all plain `ValueKey<String>` strings; the
// tests import no new name from lib/):
//
//   cookbook-free-cooking          the button "Frei kochen" (B2); existing
//   cookbook-switch-recent         the switch buttons (B26); the state
//   cookbook-switch-favourites     "chosen" is the semantics flag `selected`
//   cookbook-switch-templates      of the node that carries the key
//   cookbook-cards                 the sideways scrolling list of the row
//   cookbook-card-<id>             one card (recipe or Vorlage) in it; the
//                                  target of tap and long press
//   cookbook-card-picture-<id>     the picture inside that card
//   cookbook-new-template          the tile "Neue Vorlage" in the row
//                                  "Vorlagen"; existing
//   cookbook-row-empty             the quiet line of an empty row (B31)
//   cookbook-recipe-<id>           one row of "Alle Rezepte"; existing
//   cookbook-recipe-picture-<id>   its picture; existing
//   cookbook-recipe-heart-<id>     the heart inside that row (B44); the
//                                  state "favourite" is the semantics flag
//                                  `toggled` of the node with the key
//   cookbook-sort, cookbook-sort-<order>   as before
//   recipe-head-picture, recipe-plan, recipe-edit, recipe-more   as before
//   recipe-plan-meal-<breakfast|lunch|dinner|snack>   one meal chip of the
//                                  sheet "Für welche Tage?" (P1); the picked
//                                  one has the semantics flag `selected`
//
// The sheet itself is `EatPlanDaysSheet` (confirm button
// `EatPlanDaysSheet.confirmKey`, cell `EatPlanDaysSheet.dayKey(day)`).
//
// The kcal is read from the bar of the picture (AppKcalPicture.barKey inside
// the row or card, B25); the value line holds F, K, E only (B39). The
// macro order is also left out: a value line is tested by its numbers (found
// by their fixed colours) and its kcal text, never by the order of groups.
import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/kcal_bar_handles.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';

/// Today of the list criteria (B41 says: today is 2026-12-23).
final DateTime listToday = DateTime.utc(2026, 12, 23, 12);

/// The raw key strings of the builder contract above.
abstract final class ListKeys {
  static Key row(String id) => ValueKey<String>('cookbook-recipe-$id');
  static Key rowPicture(String id) =>
      ValueKey<String>('cookbook-recipe-picture-$id');
  static Key rowHeart(String id) =>
      ValueKey<String>('cookbook-recipe-heart-$id');
  static const freeCooking = ValueKey<String>('cookbook-free-cooking');
  static const newTemplate = ValueKey<String>('cookbook-new-template');
  static const cards = ValueKey<String>('cookbook-cards');
  static Key card(String id) => ValueKey<String>('cookbook-card-$id');
  static Key cardPicture(String id) =>
      ValueKey<String>('cookbook-card-picture-$id');
  static const emptyLine = ValueKey<String>('cookbook-row-empty');
  static Key switchButton(CardRow row) =>
      ValueKey<String>('cookbook-switch-${row.keyPart}');
  static const sort = ValueKey<String>('cookbook-sort');
  static Key sortEntry(String order) =>
      ValueKey<String>('cookbook-sort-$order');
  static const headPicture = ValueKey<String>('recipe-head-picture');
}

/// The three switch buttons of B26.
enum CardRow {
  recent('recent', 'Zuletzt gekocht'),
  favourites('favourites', 'Favoriten'),
  templates('templates', 'Vorlagen');

  new(this.keyPart, this.label);
  final String keyPart;
  final String label;
}

/// The four orders of B42: their menu key part and their label.
enum SortOrder {
  recentCook('recent-cook', 'Zuletzt gekocht'),
  newest('newest', 'Neueste zuerst'),
  name('name', 'A–Z'),
  kcal('kcal', 'Wenigste kcal zuerst');

  new(this.keyPart, this.label);
  final String keyPart;
  final String label;
}

/// A recipe with an own id, name and the day it came into the Kochbuch.
PreparedMeal listRecipe(
  String id,
  String name, {
  DateTime? added,
  List<String> lines = const ['200 g Nudeln', '1 Dose Mais'],
  double? kcal,
  double protein = 19,
  double carbs = 16,
  double fat = 21,
  String? imageUrl,
  String? recipeUrl,
  bool pinned = false,
}) {
  var recipe = savedRecipe(id: id, name: name, lines: lines);
  if (kcal != null) {
    recipe = withEstimate(
      recipe,
      kcal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
    );
  }
  return recipe.copyWith(
    createdAt: added ?? DateTime.utc(2026, 11),
    imageUrl: imageUrl,
    recipeUrl: recipeUrl,
    pinned: pinned,
  );
}

/// A Vorlage (no recipe lines) with the values of one portion.
PreparedMeal listVorlage(
  String id,
  String name, {
  double kcal = 412,
  double fat = 11,
  double carbs = 62,
  double protein = 15,
}) =>
    preparedMealTestData(
      id: id,
      name: name,
      totalPortions: 1,
      remainingPortions: 1,
    ).copyWith(
      totalKcal: kcal,
      totalFat: fat,
      totalCarbs: carbs,
      totalProtein: protein,
    );

/// What the last cooking of a recipe gave, per portion, for one portion.
RecipeLastCook lastCookOf(
  String recipeId, {
  required DateTime cookedAt,
  String? versionId,
  double? kcal,
  double? protein,
  double? carbs,
  double? fat,
  String cookingId = 'c1',
  bool notWeighed = false,
}) => RecipeLastCook(
  recipeId: recipeId,
  versionId: versionId,
  cookedAt: cookedAt,
  cookingId: cookingId,
  runPortions: 1,
  meals: [
    RecipeLastCookMeal(mealId: '$cookingId-m', portions: 1, inPieces: false),
  ],
  total: NutritionFacts(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
  lines: [
    if (notWeighed)
      const RecipeLastCookLine(
        text: '1 TL Salz',
        index: 1,
        state: RecipeLastCookLineState.notWeighed,
      ),
  ],
);

extension ListAcceptance on CookbookAcceptance {
  /// Today is [listToday] (B41), the icon server is a fake that answers
  /// nothing, and the app sees the options.
  void listOptions({
    double textScale = 1,
    AppPreferences? preferences,
    List<Override> more = const [],
  }) {
    extraOverrides = [
      ...extraOverrides,
      clockProvider.overrideWithValue(() => listToday),
      if (preferences != null)
        appPreferencesProvider.overrideWithValue(preferences),
      ...more,
    ];
    if (textScale != 1) {
      appBuilder = (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      );
    }
  }

  /// Stores [lastCooks] as the household's last cookings, as an app of the
  /// household would have.
  Future<void> seedLastCooks(
    WidgetTester tester,
    List<RecipeLastCook> lastCooks, {
    PayloadCipher? sealedWith,
  }) async {
    final repository = RecipeLastCookRepository(
      scope: (
        householdId: 'h1',
        firestore: kitchen.firestore,
        cipher: sealedWith ?? kitchen.cipher,
      ),
    );
    await tester.runAsync(() async {
      for (final last in lastCooks) {
        await repository.save(last);
      }
      // Not kitchen.settle(): its cook run barrier does not end without a
      // cook run. The batch of the save lands in a few turns.
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
  }

  /// The ids of the recipe rows on screen from top to bottom.
  List<String> rowIds(WidgetTester tester, Iterable<String> ids) {
    final onScreen =
        [
          for (final id in ids)
            if (find.byKey(ListKeys.row(id)).evaluate().isNotEmpty) id,
        ]..sort(
          (a, b) => tester
              .getTopLeft(find.byKey(ListKeys.row(a)))
              .dy
              .compareTo(tester.getTopLeft(find.byKey(ListKeys.row(b))).dy),
        );
    return onScreen;
  }

  /// The names of the recipe rows on screen from top to bottom.
  List<String> rowNames(WidgetTester tester, Map<String, String> nameOfId) => [
    for (final id in rowIds(tester, nameOfId.keys)) nameOfId[id]!,
  ];

  /// A second phone of the household: the app starts anew over the same
  /// household with the preferences [other] of that phone.
  Future<void> startOnPhone(
    WidgetTester tester,
    MemoryAppPreferences other,
  ) async {
    extraOverrides = [
      ...extraOverrides,
      appPreferencesProvider.overrideWithValue(other),
    ];
    await start(tester);
  }

  /// Chooses [order] in the sort menu.
  Future<void> chooseOrder(WidgetTester tester, SortOrder order) async {
    final button = find.byKey(ListKeys.sort);
    expect(button, findsOneWidget, reason: 'the sort button');
    await tester.tap(button);
    await settle(tester);
    final entry = find.byKey(ListKeys.sortEntry(order.keyPart));
    expect(entry, findsOneWidget, reason: 'the entry "${order.label}"');
    await tester.tap(entry);
    await settle(tester);
  }

  /// Taps the heart in the row of [recipeId] in "Alle Rezepte" (B45).
  Future<void> tapRowHeart(WidgetTester tester, String recipeId) async {
    final heart = find.byKey(ListKeys.rowHeart(recipeId));
    expect(heart, findsOneWidget, reason: 'the heart of "$recipeId"');
    await tester.tap(heart);
    await settle(tester);
  }

  /// Whether the heart with [key] is on (a favourite); needs semantics.
  bool heartIsOn(WidgetTester tester, Key key) {
    expect(find.byKey(key), findsOneWidget, reason: 'the heart $key');
    return tester.getSemantics(find.byKey(key)).flagsCollection.isToggled ==
        Tristate.isTrue;
  }

  /// Whether the switch button [row] is the chosen one; needs semantics.
  bool isChosen(WidgetTester tester, CardRow row) {
    final button = find.byKey(ListKeys.switchButton(row));
    expect(button, findsOneWidget, reason: 'the switch "${row.label}"');
    return tester.getSemantics(button).flagsCollection.isSelected ==
        Tristate.isTrue;
  }

  /// Taps the switch button [row].
  Future<void> chooseRow(WidgetTester tester, CardRow row) async {
    final button = find.byKey(ListKeys.switchButton(row));
    expect(button, findsOneWidget, reason: 'the switch "${row.label}"');
    await tester.tap(button);
    await settle(tester);
  }

  /// The ids of the cards of the row, from the first to the last: the row is
  /// shown from its start and swiped to its end (B33).
  Future<List<String>> cardIds(WidgetTester tester) async {
    final row = find.byKey(ListKeys.cards);
    if (row.evaluate().isEmpty) return const [];
    await tester.drag(row, const Offset(3000, 0));
    await tester.pump(const Duration(milliseconds: 400));
    final ids = <String>[];
    var quiet = 0;
    for (var i = 0; i < 60 && quiet < 2; i++) {
      final found = <(double, String)>[
        for (final element in find.byWidgetPredicate((w) {
          final key = w.key;
          return key is ValueKey<String> &&
              key.value.startsWith('cookbook-card-') &&
              !key.value.startsWith('cookbook-card-picture-');
        }).evaluate())
          (
            tester.getTopLeft(find.byWidget(element.widget)).dx,
            (element.widget.key! as ValueKey<String>).value.substring(
              'cookbook-card-'.length,
            ),
          ),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      final before = ids.length;
      for (final (_, id) in found) {
        if (!ids.contains(id)) ids.add(id);
      }
      quiet = ids.length == before ? quiet + 1 : 0;
      await tester.drag(row, const Offset(-200, 0));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.drag(row, const Offset(3000, 0));
    await tester.pump(const Duration(milliseconds: 400));
    return ids;
  }

  /// Taps "Zurück" of the recipe page.
  Future<void> goBack(WidgetTester tester) async {
    await tapLabel(tester, 'Zurück');
  }
}

/// The paragraphs of [row] as plain words.
List<String> wordsIn(WidgetTester tester, Finder row) => [
  for (final text in textsIn(tester, row)) plainWords(text),
];

/// What the value line of a row shows, read without its order: the kcal text
/// and the numbers by their fixed colours.
class RowValues {
  const new({
    required this.kcalText,
    required this.referenceText,
    required this.lineKcalText,
    required this.fat,
    required this.carbs,
    required this.protein,
    required this.allWords,
  });

  /// The text of the kcal bar in the picture (B25), e.g. "≈ 324 kcal" or
  /// "351 kcal"; null without a bar.
  final String? kcalText;

  /// What the kcal hold for, the second line of the bar (B53).
  final String? referenceText;

  /// A group with a number of kcal in the line under the name; B39 says the
  /// line has none, so this is null.
  final String? lineKcalText;

  /// The numbers in the fixed colours, as shown ("21"); null without.
  final String? fat;
  final String? carbs;
  final String? protein;

  /// Every paragraph of the row but the bar, as plain words.
  final List<String> allWords;
}

/// Reads the value line of the row of [id].
RowValues valuesOfRow(WidgetTester tester, String id) =>
    valuesIn(tester, find.byKey(ListKeys.row(id)), 'the row of "$id"');

/// Reads the value line inside [row] (a row or a card).
RowValues valuesIn(WidgetTester tester, Finder row, String what) {
  expect(row, findsOneWidget, reason: what);
  final accents = MetricAccentColors.of(tester.element(row));
  String? fat;
  String? carbs;
  String? protein;
  void visit(InlineSpan span) {
    if (span is! TextSpan) return;
    final color = span.style?.color;
    final text = span.text?.trim();
    if (text != null && text.isNotEmpty && color != null) {
      if (color == accents.fat) fat = text;
      if (color == accents.carbs) carbs = text;
      if (color == accents.protein) protein = text;
    }
    span.children?.forEach(visit);
  }

  final paragraphs = find.descendant(of: row, matching: find.byType(RichText));
  for (final element in paragraphs.evaluate()) {
    visit((element.widget as RichText).text);
  }
  final bar = find.descendant(
    of: row,
    matching: find.byKey(AppKcalPicture.barKey),
  );
  final barLines = bar.evaluate().isEmpty
      ? const <String>[]
      : wordsIn(tester, bar);
  final barText = barLines.firstOrNull;
  expect(barLines.length, lessThan(2), reason: 'one line (L16)');
  final words = wordsIn(tester, row);
  barLines.forEach(words.remove);
  String? lineKcal;
  for (final paragraph in words) {
    for (final group in paragraph.split(RegExp(r' · |\n'))) {
      // A number of kcal; "kcal offen" is no number.
      if (RegExp(r'\d\s*kcal').hasMatch(group)) lineKcal = group.trim();
    }
  }
  return RowValues(
    kcalText: barText,
    referenceText: barText == null ? null : spokenKcalReference(tester, row),
    lineKcalText: lineKcal,
    fat: fat,
    carbs: carbs,
    protein: protein,
    allWords: words,
  );
}

/// Expects the kcal bar of the row of [id] to read [kcalText] (null: no bar)
/// and the value line to show these numbers and no kcal text (B39, B25).
void expectValues(
  WidgetTester tester,
  String id, {
  required String? kcalText,
  String? fat,
  String? carbs,
  String? protein,
}) {
  final values = valuesOfRow(tester, id);
  expect(values.kcalText, kcalText, reason: 'bar of "$id"');
  expect(
    values.referenceText,
    kcalText == null ? null : 'pro Portion',
    reason: 'what the kcal of "$id" hold for (B53)',
  );
  expect(values.lineKcalText, isNull, reason: 'no kcal in the line of "$id"');
  expect(values.fat, fat, reason: 'fat number of "$id"');
  expect(values.carbs, carbs, reason: 'carbs number of "$id"');
  expect(values.protein, protein, reason: 'protein number of "$id"');
}

/// The paragraph of a name. A syllable break (a hyphen and a line feed, or a
/// line feed for a space) is allowed in it, so it is compared without the
/// break: the whole name shows.
Finder nameOf(String name, {required Finder within}) => paragraphWhere(
  (words) => words.replaceAll('-\n', '').replaceAll('\n', ' ') == name,
  within: within,
  description: 'a name "$name"',
);
