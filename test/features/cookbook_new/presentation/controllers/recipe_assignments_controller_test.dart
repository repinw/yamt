import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_assignments_controller.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../helpers/fake_recipe_assignment_client.dart';

PreparedMeal _recipe(String id, {List<String> lines = const ['1 Zwiebel']}) =>
    PreparedMeal(
      id: id,
      name: 'Rezept $id',
      totalPortions: 2,
      remainingPortions: 2,
      totalKcal: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      createdAt: DateTime.utc(2026, 11),
      updatedAt: DateTime.utc(2026, 11),
      components: const [],
      recipeIngredients: lines,
      recipeInstructions: const ['Schneiden.'],
    );

/// Waits for what the real asynchronous fakes do next.
Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 400 && !condition(); i += 1) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(condition(), isTrue);
}

/// Gives a wrong ask the time to show.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 80));

({
  ProviderContainer container,
  FakePreparedMealTemplateRepository templates,
  FakeRecipeAssignmentClient client,
  List<List<String>> states,
})
_setup(
  List<PreparedMeal> recipes, {
  FakePreparedMealTemplateRepository? templates,
  FakeRecipeAssignmentClient? client,
}) {
  final repository =
      templates ?? FakePreparedMealTemplateRepository(templates: recipes);
  final fake = client ?? FakeRecipeAssignmentClient();
  final container = ProviderContainer(
    overrides: [
      preparedMealTemplateRepositoryProvider.overrideWithValue(repository),
      recipeAssignmentTemplateClientProvider.overrideWithValue(fake.request),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
    ],
  );
  addTearDown(container.dispose);
  final states = <List<String>>[];
  container.listen(
    recipeAssignmentsControllerProvider,
    (_, next) => states.add(next),
    fireImmediately: true,
  );
  return (
    container: container,
    templates: repository,
    client: fake,
    states: states,
  );
}

bool _assigned(PreparedMeal recipe) => recipe.recipeAiAssignment != null;

void main() {
  group('RecipeAssignmentsController sweep', () {
    test('fills in every recipe that lacks an assignment, one ask at a '
        'time, and asks nothing more when the Kochbuch changes', () async {
      final s = _setup([_recipe('a'), _recipe('b')]);

      await _until(() => s.templates.templates.every(_assigned));
      await _settle();

      expect(s.client.calls, 2);
      expect(s.client.mostRunning, 1);
      expect(s.states, [<String>[]]);

      await s.templates.save(
        s.templates.templates.first.copyWith(name: 'Anders'),
      );
      await _settle();

      expect(s.client.calls, 2);
    });

    test('a changed line is asked for again', () async {
      final s = _setup([_recipe('a')]);
      await _until(
        () => s.templates.templates.single.recipeAiAssignment != null,
      );

      await s.templates.save(
        s.templates.templates.single.copyWith(
          recipeIngredients: ['2 Zwiebeln'],
        ),
      );
      await _until(() => s.client.calls == 2);
      await _until(
        () => s.templates.templates.single.recipeAiAssignment!.isFor(
          ['2 Zwiebeln'],
          const ['Schneiden.'],
        ),
      );
    });

    test('a second start asks nothing for recipes that have their '
        'assignment', () async {
      final first = _setup([_recipe('a')]);
      await _until(() => _assigned(first.templates.templates.single));

      final second = _setup(const [], templates: first.templates);
      await _settle();

      expect(second.client.calls, 0);
      expect(first.client.calls, 1);
    });

    test('asks nothing for a recipe without ingredient lines', () async {
      final s = _setup([_recipe('a', lines: const [])]);

      await _settle();

      expect(s.client.calls, 0);
    });

    test('an unusable answer skips that recipe and goes on with the '
        'next, and gives no notice', () async {
      final s = _setup([_recipe('a'), _recipe('b')]);
      s.client.answer = (inputs) {
        final lines = inputs['lines']! as List<Object?>;
        final steps = inputs['steps']! as List<Object?>;
        // The answer for Rezept a has too few steps (the count of lines is
        // not checked any more).
        return {
          'lines': [
            for (final _ in lines) {'symbol': 'other'},
          ],
          'steps': [
            if (inputs['name'] != 'Rezept a')
              for (final _ in steps) {'lines': <Object?>[]},
          ],
        };
      };

      await _until(
        () => s.templates.templates.where((r) => r.id == 'b').every(_assigned),
      );
      await _settle();

      expect(s.client.calls, 2);
      expect(s.states, [<String>[]]);
      expect(
        s.templates.templates.firstWhere((r) => r.id == 'a').recipeAiAssignment,
        isNull,
      );
    });

    test('stops at the first failure that is no unusable answer, for this '
        'app run, and records none', () async {
      final s = _setup([_recipe('a'), _recipe('b')]);
      s.client.failure = Exception('offline');

      await _until(() => s.client.calls == 1);
      await _settle();

      expect(s.client.calls, 1);
      expect(s.states, [<String>[]]);

      s.client.failure = null;
      await s.templates.save(_recipe('c'));
      await _settle();

      expect(s.client.calls, 1);
      expect(s.templates.templates.any(_assigned), isFalse);
    });
  });

  group('RecipeAssignmentsController.assignSaved', () {
    test(
      'assigns a recipe saved after the sweep and gives no notice',
      () async {
        final s = _setup([_recipe('a')]);
        await _until(() => _assigned(s.templates.templates.single));
        await s.templates.save(_recipe('b'));
        await _until(() => s.templates.templates.every(_assigned));

        await s.container
            .read(recipeAssignmentsControllerProvider.notifier)
            .assignSaved('b');

        expect(s.states, [<String>[]]);
      },
    );

    test('asks again after the sweep stopped or tried the recipe, and '
        'gives no notice when it works', () async {
      final s = _setup([_recipe('a')]);
      s.client.failure = Exception('offline');
      await _until(() => s.client.calls == 1);
      await _settle();
      s.client.failure = null;

      await s.container
          .read(recipeAssignmentsControllerProvider.notifier)
          .assignSaved('a');

      expect(s.client.calls, 2);
      expect(_assigned(s.templates.templates.single), isTrue);
      expect(s.states, [<String>[]]);
    });

    test('records the id of a recipe the AI did not answer for, once per '
        'try', () async {
      final s = _setup([_recipe('a')]);
      s.client.failure = Exception('offline');
      await _until(() => s.client.calls == 1);
      await _settle();
      final controller = s.container.read(
        recipeAssignmentsControllerProvider.notifier,
      );

      await controller.assignSaved('a');

      expect(s.client.calls, 2);
      expect(s.states, [
        <String>[],
        ['a'],
      ]);

      await controller.assignSaved('a');

      expect(s.states.last, ['a', 'a']);
    });

    test('an answer that cannot be used is recorded too', () async {
      final s = _setup([_recipe('a')]);
      s.client.noAnswer = true;
      await _until(() => s.client.calls == 1);
      await _settle();

      await s.container
          .read(recipeAssignmentsControllerProvider.notifier)
          .assignSaved('a');

      expect(s.states.last, ['a']);
      expect(s.templates.templates.single.recipeAiAssignment, isNull);
    });

    test('waits for a recipe that shows in the Kochbuch a moment after its '
        'save, then assigns it', () async {
      final s = _setup(const []);
      final controller = s.container.read(
        recipeAssignmentsControllerProvider.notifier,
      );
      await _settle();

      final done = controller.assignSaved('a');
      await _settle();
      expect(s.client.calls, 0);
      await s.templates.save(_recipe('a'));
      await done;
      await _until(() => _assigned(s.templates.templates.single));

      expect(s.states, [<String>[]]);
    });
  });
}
