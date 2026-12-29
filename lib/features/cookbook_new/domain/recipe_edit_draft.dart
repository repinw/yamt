import 'dart:math' show max;
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/core/utils/flexible_decimal_parser.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_edit_row.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_difference.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_line_scaling.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';

/// What the cook changes of a saved recipe on "Bearbeiten": the lines, steps,
/// and portions of the Fassung the edit starts from, and the name and photo of
/// the recipe.
@immutable
class RecipeEditDraft {
  const new _({
    required this.saved,
    required this.version,
    required this.base,
    required this.baseOriginals,
    required this.name,
    required this.portions,
    required this.rows,
    required this.steps,
    this.photo,
  });

  /// The draft that starts from [version] of the recipe [saved], or from the
  /// Original without one.
  factory from(PreparedMeal saved, RecipeVersion? version) {
    final base = version?.applyTo(saved) ?? saved;
    final originals = version?.originals ?? saved.recipeIngredients;
    final portions = max(1, base.totalPortions);
    return RecipeEditDraft._(
      saved: saved,
      version: version,
      base: base,
      baseOriginals: originals,
      name: saved.name,
      portions: portions,
      rows: [
        for (final (index, text) in base.recipeIngredients.indexed)
          RecipeEditRow(
            text: text,
            portions: portions,
            baseIndex: index,
            factor: 1,
            original: originals.elementAtOrNull(index),
          ),
      ],
      steps: [
        for (final step in base.recipeInstructions)
          RecipeEditorLine(text: step),
      ],
    );
  }

  /// The stored recipe, the Original.
  final PreparedMeal saved;

  /// The Fassung the edit starts from; `null` for the Original.
  final RecipeVersion? version;

  /// [saved] with the lines of [version].
  final PreparedMeal base;

  /// The Original's line of each line of [base].
  final List<String?> baseOriginals;

  /// The recipe's name, for every Fassung.
  final String name;

  /// The portions the lines show.
  final int portions;

  /// The ingredient lines.
  final List<RecipeEditRow> rows;

  /// The preparation steps.
  final List<RecipeEditorLine> steps;

  /// The photo picked here.
  final Uint8List? photo;

  /// The portions of the Original.
  int get originalPortions => max(1, saved.totalPortions);

  /// The lines as they read at [portions].
  List<String> get ingredients => [
    for (final row in rows) row.textFor(portions),
  ];

  /// The steps that are not empty.
  List<String> get stepTexts => [
    for (final step in steps)
      if (step.text.trim().isNotEmpty) step.text.trim(),
  ];

  /// The name to store; an emptied field keeps the old one.
  String get savedName => name.trim().isEmpty ? saved.name : name.trim();

  /// Whether the name or the photo differ.
  bool get hasRecipeChanges => savedName != saved.name || photo != null;

  /// Whether the lines, steps, or portions differ from where they started.
  bool get hasContentChanges =>
      portions != max(1, base.totalPortions) ||
      !const ListEquality<String>().equals(
        ingredients,
        base.recipeIngredients,
      ) ||
      !const ListEquality<int?>().equals(
        [for (final row in rows) row.baseIndex],
        [for (var i = 0; i < base.recipeIngredients.length; i++) i],
      ) ||
      !const ListEquality<String>().equals(stepTexts, base.recipeInstructions);

  /// Whether anything differs.
  bool get hasChanges => hasRecipeChanges || hasContentChanges;

  /// What the lines at [index] changes against the Original's line; `null`
  /// when it is that line at these portions.
  RecipeDifferencePart? changeOf(int index) {
    final row = rows[index];
    final original = row.original;
    return original == null
        ? null
        : recipeLineDifference(
            _differenceLine(row),
            scaleRecipeLine(original, portions / originalPortions),
            0,
          );
  }

  /// The kcal and macros of the line at [index] by the estimate of [base], for
  /// its amount and [portions]; `null` for a line the estimate does not know,
  /// such as one with another food.
  RecipeLineNutrition? nutritionOf(int index) {
    final RecipeEditRow(:baseIndex, :factor) = rows[index];
    final values = base.fittingRecipeEstimate?.lines;
    if (baseIndex == null || factor == null) return null;
    return values
        ?.elementAtOrNull(baseIndex)
        ?.scaled(factor * portions / max(1, base.totalPortions));
  }

  /// What the draft changes against the Original.
  RecipeDifference get difference => recipeDifference(
    original: saved,
    portions: portions,
    lines: [for (final row in rows) _differenceLine(row)],
    steps: stepTexts,
    tolerance: 0,
  );

  /// The content of a Fassung of this draft.
  RecipeVersionContent get content => recipeVersionContent(
    base: base,
    baseOriginals: version?.originals,
    lines: [
      for (final row in rows)
        RecipeVersionLineEdit(
          text: row.textFor(portions),
          baseIndex: row.baseIndex,
          factor: switch (row.factor) {
            final factor? => factor * portions / max(1, base.totalPortions),
            null => null,
          },
        ),
    ],
    steps: stepTexts,
    portions: portions,
  );

  /// This draft with the typed name.
  RecipeEditDraft withName(String name) => _copy(name: name);

  /// This draft for [portions] portions.
  RecipeEditDraft withPortions(int portions) =>
      portions < 1 ? this : _copy(portions: portions);

  /// This draft with the picked photo.
  RecipeEditDraft withPhoto(Uint8List photo) => _copy(photo: photo);

  /// This draft with the line at [index] taking the typed amount; nothing
  /// changes for an empty one or 0.
  RecipeEditDraft withAmount(int index, String typed) {
    final amount = parseFlexibleDecimal(typed.trim());
    if (amount == null || amount <= 0) return this;
    return _withRow(index, rows[index].withAmount(amount, portions));
  }

  /// This draft with the line at [index] swapped for [typed], which keeps the
  /// line's amount unless it names one.
  RecipeEditDraft withSwap(int index, String typed) => typed.trim().isEmpty
      ? this
      : _withRow(index, rows[index].swapped(typed.trim(), portions));

  /// This draft without the line at [index].
  RecipeEditDraft withoutRow(int index) =>
      _copy(rows: [...rows]..removeAt(index));

  /// This draft with the typed [lines] after the others.
  RecipeEditDraft withAddedRows(List<String> lines) => lines.isEmpty
      ? this
      : _copy(
          rows: [
            ...rows,
            for (final line in lines)
              RecipeEditRow(text: line, portions: portions),
          ],
        );

  /// This draft with the last [count] lines as the one line [text].
  RecipeEditDraft withMergedRows(int count, String text) => count > rows.length
      ? this
      : _copy(
          rows: [
            ...rows.take(rows.length - count),
            RecipeEditRow(text: text, portions: portions),
          ],
        );

  /// This draft with [steps].
  RecipeEditDraft withSteps(List<RecipeEditorLine> steps) =>
      _copy(steps: steps);

  RecipeDifferenceLine _differenceLine(RecipeEditRow row) =>
      RecipeDifferenceLine(
        text: row.textFor(portions),
        original: row.original,
        food: row.food,
      );

  // Takes the line of [base] back once the edit reads as it did.
  RecipeEditDraft _withRow(int index, RecipeEditRow row) {
    var next = row;
    if (row.baseIndex case final baseIndex?) {
      final started = RecipeEditRow(
        text: base.recipeIngredients[baseIndex],
        portions: max(1, base.totalPortions),
        baseIndex: baseIndex,
        factor: 1,
        original: row.original,
      );
      if (started.textFor(portions) == row.textFor(portions)) next = started;
    }
    return _copy(rows: [...rows]..[index] = next);
  }

  RecipeEditDraft _copy({
    String? name,
    int? portions,
    List<RecipeEditRow>? rows,
    List<RecipeEditorLine>? steps,
    Uint8List? photo,
  }) => RecipeEditDraft._(
    saved: saved,
    version: version,
    base: base,
    baseOriginals: baseOriginals,
    name: name ?? this.name,
    portions: portions ?? this.portions,
    rows: rows ?? this.rows,
    steps: steps ?? this.steps,
    photo: photo ?? this.photo,
  );
}
