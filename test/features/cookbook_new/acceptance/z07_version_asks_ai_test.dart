// Z7: a Fassung asks the AI only for new or swapped lines and changed steps.
// Every row of both tables is driven through the public entries: the content
// of the edits and the saving of a version, with a call count on the fake AI
// of both kinds.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'version_harness.dart';

typedef _Row = ({
  String name,
  PreparedMeal base,
  List<RecipeVersionLineEdit> Function(PreparedMeal) edits,
  List<String>? steps,
  int? portions,
  bool estimate,
  bool assignment,
});

_Row _row(
  String name,
  PreparedMeal base,
  List<RecipeVersionLineEdit> Function(PreparedMeal) edits, {
  List<String>? steps,
  int? portions,
  bool estimate = false,
  bool assignment = false,
}) => (
  name: name,
  base: base,
  edits: edits,
  steps: steps,
  portions: portions,
  estimate: estimate,
  assignment: assignment,
);

List<RecipeVersionLineEdit> _grown(PreparedMeal base) => [
  for (final (i, line) in base.recipeIngredients.indexed)
    RecipeVersionLineEdit(text: '$line x1.5', baseIndex: i, factor: 1.5),
];

final PreparedMeal _idea = originalRecipe();
final PreparedMeal _hand = originalRecipe(hasLineValues: false);
final PreparedMeal _noEstimate = originalRecipe(hasEstimate: false);
final PreparedMeal _ideaNoSteps = originalRecipe(
  stepCount: 0,
  hasAssignment: false,
);
final PreparedMeal _handNoSteps = originalRecipe(
  hasLineValues: false,
  stepCount: 0,
  hasAssignment: false,
);

final List<_Row> _rows = <_Row>[
  _row('nothing', _idea, keepAll),
  _row('only the portions, a Rezeptidee', _idea, _grown, portions: 6),
  _row('only the portions, typed by hand', _hand, _grown, portions: 6),
  _row(
    "one line's amount, a Rezeptidee",
    _idea,
    (b) => editLines(b, amount: {3: ('2 Zwiebeln', 2)}),
  ),
  _row(
    "one line's amount, typed by hand",
    _hand,
    (b) => editLines(b, amount: {3: ('2 Zwiebeln', 2)}),
    estimate: true,
  ),
  _row('a line removed, a Rezeptidee', _idea, (b) => editLines(b, remove: {4})),
  _row(
    'a line removed, typed by hand',
    _hand,
    (b) => editLines(b, remove: {4}),
    estimate: true,
  ),
  _row(
    'a line swapped',
    _idea,
    (b) => editLines(b, swap: {1: '800 g Chinakohl'}),
    estimate: true,
    assignment: true,
  ),
  _row(
    'a line added',
    _idea,
    (b) => editLines(b, add: ['50 g Sahne']),
    estimate: true,
    assignment: true,
  ),
  _row(
    "a step's text changed",
    _idea,
    keepAll,
    steps: ['Das Hack scharf anbraten.', ...originalSteps.skip(1)],
    assignment: true,
  ),
  _row(
    'a step added',
    _idea,
    keepAll,
    steps: [...originalSteps, 'Servieren.'],
    assignment: true,
  ),
  _row(
    'a step removed',
    _idea,
    keepAll,
    steps: originalSteps.take(2).toList(),
    assignment: true,
  ),
  _row(
    'one swapped, one added, two amounts changed',
    _idea,
    (b) => editLines(
      b,
      swap: {1: '800 g Chinakohl'},
      add: ['50 g Sahne'],
      amount: {0: ('400 g Rinderhack', 0.8), 3: ('2 Zwiebeln', 2)},
    ),
    estimate: true,
    assignment: true,
  ),
  _row(
    'only amounts, but the Fassung has no estimate',
    _noEstimate,
    (b) => editLines(b, amount: {0: ('400 g Rinderhack', 0.8)}),
    estimate: true,
  ),
  // Without steps: never sent for the step assignment (E57).
  _row(
    'no steps: a line swapped',
    _ideaNoSteps,
    (b) => editLines(b, swap: {1: '800 g Chinakohl'}),
    estimate: true,
  ),
  _row(
    'no steps: a line added',
    _ideaNoSteps,
    (b) => editLines(b, add: ['50 g Sahne']),
    estimate: true,
  ),
  _row(
    'no steps: only amounts, a Rezeptidee',
    _ideaNoSteps,
    (b) => editLines(b, amount: {3: ('2 Zwiebeln', 2)}),
  ),
  _row(
    'no steps: a line removed, a Rezeptidee',
    _ideaNoSteps,
    (b) => editLines(b, remove: {4}),
  ),
  _row(
    'no steps: only amounts, typed by hand',
    _handNoSteps,
    (b) => editLines(b, amount: {3: ('2 Zwiebeln', 2)}),
    estimate: true,
  ),
  _row(
    'no steps: a line removed, typed by hand',
    _handNoSteps,
    (b) => editLines(b, remove: {4}),
    estimate: true,
  ),
  _row(
    'no steps: the first step added',
    _ideaNoSteps,
    keepAll,
    steps: ['Alles braten.'],
    assignment: true,
  ),
  _row(
    'the last step removed',
    originalRecipe(stepCount: 1),
    keepAll,
    steps: const [],
  ),
];

void main() {
  for (final row in _rows) {
    test('Z7: ${row.name}: estimate asked ${row.estimate}, assignment asked '
        '${row.assignment}', () async {
      final app = await VersionApp.open(recipes: [row.base]);
      final other = versionOf(row.base, id: 'other', name: 'Mit Hähnchenhack');
      await app.versions.save(other);
      await app.settle();
      final otherRaw = await app.store.raw();
      final recipeBefore = jsonEncode(row.base.toJson());

      final content = contentOf(
        row.base,
        row.edits(row.base),
        steps: row.steps,
        portions: row.portions,
      );
      expect(content.needsEstimate, row.estimate);
      expect(content.needsAssignment, row.assignment);
      await app.service.saveNew(
        recipe: row.base,
        content: content,
        name: 'Fassung 1',
      );
      await app.settle();

      // Once for the whole saving, never one call per line.
      expect(app.estimates.calls, row.estimate ? 1 : 0);
      expect(app.assignments.calls, row.assignment ? 1 : 0);
      final saved = (await app.stored()).firstWhere(
        (v) => v.name == 'Fassung 1',
      );
      final estimate = saved.estimate;
      expect(estimate, isNotNull);
      expect(estimate!.isFor(saved.ingredients, saved.portions), isTrue);
      expect(estimate.kcal == 999, row.estimate);
      if (saved.steps.isEmpty) {
        expect(saved.assignment, isNull);
      } else {
        final assignment = saved.assignment!;
        expect(assignment.isFor(saved.ingredients, saved.steps), isTrue);
        expect(
          assignment.steps.first.lines.any((l) => l.mention == 'AI'),
          row.assignment,
        );
      }
      // The Original and the other Fassungen stay byte for byte.
      expect(jsonEncode(app.templates.templates.single.toJson()), recipeBefore);
      expectSameRaw(await app.store.raw(), otherRaw);
    });
  }
}
