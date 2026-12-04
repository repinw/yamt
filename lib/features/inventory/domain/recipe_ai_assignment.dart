import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

part 'recipe_ai_assignment.g.dart';

/// The key that tells whether a recipe's ingredient [lines] or [steps]
/// changed since the AI assignment: both lists in their order. Portions, the
/// name, and the photo are not part of it.
String recipeAssignmentKey(List<String> lines, List<String> steps) =>
    jsonEncode([lines, steps]);

/// What the AI made of a recipe's ingredient lines and steps: a symbol for
/// each ingredient line and the ingredient lines each step uses.
@immutable
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RecipeAiAssignment {
  /// Creates the assignment made for the recipe with the
  /// [recipeAssignmentKey] [key]; [lines] holds one entry per ingredient
  /// line and [steps] one per step.
  const new({required this.key, required this.lines, required this.steps});

  /// Creates a [RecipeAiAssignment] from json.
  factory fromJson(Map<String, dynamic> json) =>
      _$RecipeAiAssignmentFromJson(json);

  /// The [recipeAssignmentKey] of the lines and steps it was made from.
  final String key;

  /// The symbol of each ingredient line, in the order of the lines.
  final List<RecipeLineSymbol> lines;

  /// The ingredient lines each step uses, in the order of the steps.
  final List<RecipeStepAssignment> steps;

  /// Whether the assignment was made from these ingredient [lines] and
  /// [steps]. Read it only while this is true.
  bool isFor(List<String> lines, List<String> steps) =>
      key == recipeAssignmentKey(lines, steps);

  /// The symbol of ingredient line [line]; [ShoppingItemIcon.other] when the
  /// stored name is no longer a symbol.
  ShoppingItemIcon symbolOf(int line) =>
      ShoppingItemIcon.values.asNameMap()[lines[line].symbol] ??
      ShoppingItemIcon.other;

  /// The ingredient lines step [step] uses.
  List<RecipeStepLine> linesOfStep(int step) => steps[step].lines;

  /// To json.
  Map<String, dynamic> toJson() => _$RecipeAiAssignmentToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeAiAssignment &&
          other.key == key &&
          const ListEquality<RecipeLineSymbol>().equals(other.lines, lines) &&
          const ListEquality<RecipeStepAssignment>().equals(other.steps, steps);

  @override
  int get hashCode => Object.hash(
    key,
    const ListEquality<RecipeLineSymbol>().hash(lines),
    const ListEquality<RecipeStepAssignment>().hash(steps),
  );
}

/// The symbol the AI chose for one ingredient line.
@immutable
@JsonSerializable(fieldRename: FieldRename.snake)
class RecipeLineSymbol {
  /// Creates the symbol with the name [symbol] of a [ShoppingItemIcon].
  const new({required this.symbol});

  /// Creates a [RecipeLineSymbol] from json.
  factory fromJson(Map<String, dynamic> json) =>
      _$RecipeLineSymbolFromJson(json);

  /// The name of the symbol, as the server names it.
  final String symbol;

  /// To json.
  Map<String, dynamic> toJson() => _$RecipeLineSymbolToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeLineSymbol && other.symbol == symbol;

  @override
  int get hashCode => symbol.hashCode;
}

/// The ingredient lines one step of a recipe uses.
@immutable
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RecipeStepAssignment {
  /// Creates the assignment of a step from the [lines] it uses.
  const new({required this.lines});

  /// Creates a [RecipeStepAssignment] from json.
  factory fromJson(Map<String, dynamic> json) =>
      _$RecipeStepAssignmentFromJson(json);

  /// The ingredient lines the step uses.
  final List<RecipeStepLine> lines;

  /// To json.
  Map<String, dynamic> toJson() => _$RecipeStepAssignmentToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeStepAssignment &&
          const ListEquality<RecipeStepLine>().equals(other.lines, lines);

  @override
  int get hashCode => const ListEquality<RecipeStepLine>().hash(lines);
}

/// One ingredient line a step uses, and where the step names it.
@immutable
@JsonSerializable(fieldRename: FieldRename.snake)
class RecipeStepLine {
  /// Creates the use of ingredient line [line] with the words [mention].
  const new({required this.line, required this.mention});

  /// Creates a [RecipeStepLine] from json.
  factory fromJson(Map<String, dynamic> json) => _$RecipeStepLineFromJson(json);

  /// The index of the ingredient line, counted from 0.
  final int line;

  /// The exact part of the step that names the food; empty when the step
  /// does not name it.
  final String mention;

  /// To json.
  Map<String, dynamic> toJson() => _$RecipeStepLineToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeStepLine && other.line == line && other.mention == mention;

  @override
  int get hashCode => Object.hash(line, mention);
}
