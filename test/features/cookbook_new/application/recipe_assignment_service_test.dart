import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/application/vorlage_as_recipe.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_recipe_assignment_client.dart';

const _lines = ['1 Zwiebel', '200 g Mehl'];
const _steps = ['Die Zwiebel schneiden.', 'Alles mischen.'];

PreparedMeal _recipe({
  List<String> lines = _lines,
  List<String> steps = _steps,
  List<PreparedMealComponent> components = const [],
  RecipeAiAssignment? assignment,
}) => PreparedMeal(
  id: 'r',
  name: 'Brot',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 11),
  updatedAt: DateTime.utc(2026, 11),
  components: components,
  recipeIngredients: lines,
  recipeInstructions: steps,
  recipeAiAssignment: assignment,
);

RecipeAiAssignment _assignmentFor(
  List<String> lines,
  List<String> steps, {
  String symbol = 'meat',
}) => RecipeAiAssignment(
  key: recipeAssignmentKey(lines, steps),
  lines: [for (final _ in lines) RecipeLineSymbol(symbol: symbol)],
  steps: [for (final _ in steps) const RecipeStepAssignment(lines: [])],
);

PreparedMealComponent _piece(String id, String name, int amount) {
  final item = InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime.utc(2026, 10),
    storeName: 'Store',
    quantity: 4,
    initialQuantity: 4,
  );
  return PreparedMealComponent(
    inventoryItemId: id,
    name: name,
    brand: null,
    imageUrl: null,
    usedAmount: amount,
    usedUnit: InventoryAmountUnit.piece,
    totalKcal: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    sourceItemSnapshot: item,
  );
}

({
  ProviderContainer container,
  FakePreparedMealTemplateRepository templates,
  FakeRecipeAssignmentClient client,
})
_setup(List<PreparedMeal> recipes) {
  final templates = FakePreparedMealTemplateRepository(templates: recipes);
  final client = FakeRecipeAssignmentClient();
  final container = ProviderContainer(
    overrides: [
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      recipeAssignmentTemplateClientProvider.overrideWithValue(client.request),
    ],
  );
  addTearDown(container.dispose);
  return (container: container, templates: templates, client: client);
}

Future<bool> _assign(ProviderContainer container) =>
    container.read(recipeAssignmentServiceProvider).assign('r');

void main() {
  group('RecipeAssignmentService.assign', () {
    test('asks with the name, lines, and steps and saves the answer on the '
        'recipe', () async {
      final s = _setup([_recipe()]);
      s.client.answer = (inputs) => {
        'lines': [
          {'symbol': 'vegetable'},
          {'symbol': 'grain'},
        ],
        'steps': [
          {
            'lines': [
              {'line': 0, 'mention': 'Zwiebel'},
            ],
          },
          {'lines': <Object?>[]},
        ],
      };

      final saved = await _assign(s.container);

      expect(saved, isTrue);
      expect(s.client.inputs.single, {
        'name': 'Brot',
        'lines': _lines,
        'steps': _steps,
      });
      final assignment = s.templates.templates.single.recipeAiAssignment!;
      expect(assignment.isFor(_lines, _steps), isTrue);
      expect(assignment.lines.map((l) => l.symbol), ['vegetable', 'grain']);
      expect(assignment.linesOfStep(0).single.mention, 'Zwiebel');
      expect(s.templates.templates.single.name, 'Brot');
    });

    test('skips the ask when the assignment fits', () async {
      final fits = _assignmentFor(_lines, _steps);
      final s = _setup([_recipe(assignment: fits)]);

      final result = await _assign(s.container);

      expect(result, isTrue);
      expect(s.client.calls, 0);
      expect(s.templates.writeCount, 0);
    });

    test(
      'asks again when a line or a step changed since the assignment',
      () async {
        final s = _setup([
          _recipe(
            steps: ['Anders.', _steps[1]],
            assignment: _assignmentFor(_lines, _steps),
          ),
        ]);

        await _assign(s.container);

        expect(s.client.calls, 1);
        expect(
          s.templates.templates.single.recipeAiAssignment!.isFor(_lines, [
            'Anders.',
            _steps[1],
          ]),
          isTrue,
        );
      },
    );

    test('asks nothing for a recipe without ingredient lines', () async {
      final s = _setup([_recipe(lines: [])]);

      expect(await _assign(s.container), isTrue);
      expect(s.client.calls, 0);
    });

    test('is false and asks nothing for a recipe that is gone', () async {
      final s = _setup([]);

      expect(await _assign(s.container), isFalse);
      expect(s.client.calls, 0);
    });

    test('a second caller joins the ask that is running', () async {
      final s = _setup([_recipe()]);
      s.client.hold();

      final first = _assign(s.container);
      final second = _assign(s.container);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      s.client.release();

      expect(await first, isTrue);
      expect(await second, isTrue);
      expect(s.client.calls, 1);
      expect(s.templates.writeCount, 1);
    });

    test(
      'a later caller finds the saved assignment and asks nothing',
      () async {
        final s = _setup([_recipe()]);

        await _assign(s.container);
        final again = await _assign(s.container);

        expect(again, isTrue);
        expect(s.client.calls, 1);
      },
    );

    group('an answer that cannot be used', () {
      test('throws a FormatException, is not asked again in this app run, '
          'and saves nothing', () async {
        final s = _setup([_recipe()])..client.noAnswer = true;

        await expectLater(
          _assign(s.container),
          throwsA(isA<FormatException>()),
        );
        final again = await _assign(s.container);

        expect(again, isFalse);
        expect(s.client.calls, 1);
        expect(s.templates.templates.single.recipeAiAssignment, isNull);
        expect(s.templates.writeCount, 0);
      });

      test('a changed line is a new ask', () async {
        final s = _setup([_recipe()])..client.noAnswer = true;
        await expectLater(
          _assign(s.container),
          throwsA(isA<FormatException>()),
        );

        s.client.noAnswer = false;
        s.templates.templates = [
          _recipe(lines: ['2 Zwiebeln', _lines[1]]),
        ];
        final saved = await _assign(s.container);

        expect(saved, isTrue);
        expect(s.client.calls, 2);
      });

      test('a shape that does not match the recipe is unusable too', () async {
        final s = _setup([_recipe()]);
        s.client.answer = (_) => {'lines': <Object?>[], 'steps': <Object?>[]};

        await expectLater(
          _assign(s.container),
          throwsA(isA<FormatException>()),
        );
        expect(await _assign(s.container), isFalse);
        expect(s.client.calls, 1);
      });
    });

    test(
      'another failure throws and is asked again by the next caller',
      () async {
        final s = _setup([_recipe()])..client.failure = Exception('offline');

        await expectLater(_assign(s.container), throwsA(isA<Exception>()));
        s.client.failure = null;
        final saved = await _assign(s.container);

        expect(saved, isTrue);
        expect(s.client.calls, 2);
      },
    );

    test('a failing save throws', () async {
      final s = _setup([_recipe()]);
      s.templates.failWrites = true;

      await expectLater(_assign(s.container), throwsA(isA<StateError>()));
    });

    test('drops the write and says false when the lines changed while the AI '
        'was answering', () async {
      final s = _setup([_recipe()]);
      s.client.answer = (inputs) {
        s.templates.templates = [
          _recipe(lines: ['3 Zwiebeln', _lines[1]]),
        ];
        return {
          'lines': [
            {'symbol': 'vegetable'},
            {'symbol': 'grain'},
          ],
          'steps': [
            for (final _ in _steps) {'lines': <Object?>[]},
          ],
        };
      };

      final saved = await _assign(s.container);

      expect(saved, isFalse);
      expect(s.templates.templates.single.recipeAiAssignment, isNull);
      expect(s.templates.writeCount, 0);
    });

    test('drops the write and says false when a step changed while the AI '
        'was answering', () async {
      final s = _setup([_recipe()]);
      s.client.answer = (inputs) {
        s.templates.templates = [
          _recipe(steps: ['Neu.', _steps[1]]),
        ];
        return {
          'lines': [
            {'symbol': 'vegetable'},
            {'symbol': 'grain'},
          ],
          'steps': [
            for (final _ in _steps) {'lines': <Object?>[]},
          ],
        };
      };

      expect(await _assign(s.container), isFalse);
      expect(s.templates.templates.single.recipeAiAssignment, isNull);
    });

    test('keeps an assignment that fits and came first', () async {
      final first = _assignmentFor(_lines, _steps);
      final s = _setup([_recipe()]);
      s.client.answer = (inputs) {
        s.templates.templates = [_recipe(assignment: first)];
        return {
          'lines': [
            {'symbol': 'vegetable'},
            {'symbol': 'grain'},
          ],
          'steps': [
            for (final _ in _steps) {'lines': <Object?>[]},
          ],
        };
      };

      final saved = await _assign(s.container);

      expect(saved, isTrue);
      expect(s.templates.templates.single.recipeAiAssignment, first);
      expect(s.templates.writeCount, 0);
    });

    test(
      'a recipe that is gone while the AI was answering gives false',
      () async {
        final s = _setup([_recipe()]);
        s.client.answer = (inputs) {
          s.templates.templates = [];
          return {
            'lines': [
              {'symbol': 'vegetable'},
              {'symbol': 'grain'},
            ],
            'steps': [
              for (final _ in _steps) {'lines': <Object?>[]},
            ],
          };
        };

        expect(await _assign(s.container), isFalse);
      },
    );

    test('a Vorlage gets one line per food as its page shows them', () async {
      final vorlage = _recipe(
        lines: [],
        steps: [],
        components: [_piece('a', 'Ei', 2), _piece('b', 'Milch', 1)],
      );
      final lines = [
        for (final (:line, food: _) in vorlageFoods(
          vorlage,
          const TemplateIngredientParser(),
        ))
          line,
      ];
      final s = _setup([vorlage]);

      final saved = await _assign(s.container);

      expect(saved, isTrue);
      expect(lines, hasLength(2));
      expect(s.client.inputs.single['lines'], lines);
      expect(s.client.inputs.single['steps'], isEmpty);
      final assignment = s.templates.templates.single.recipeAiAssignment!;
      expect(assignment.isFor(lines, const []), isTrue);
      expect(assignment.lines, hasLength(2));
    });

    test('a recipe with its own lines uses them, not its components', () async {
      final s = _setup([
        _recipe(components: [_piece('a', 'Ei', 2)]),
      ]);

      await _assign(s.container);

      expect(s.client.inputs.single['lines'], _lines);
    });
  });
}
