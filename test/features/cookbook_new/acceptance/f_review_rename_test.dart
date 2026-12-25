// F11, F12: renaming a Fassung only keeps what arrived meanwhile and asks no
// AI; when reading the Fassungen fails after "Weiter" a message shows, and a
// double tap opens one sheet.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_estimate_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';

import 'edit_harness.dart';

/// The service whose read of the Fassungen fails once [failing] is set.
class _FlakyService extends RecipeVersionService {
  new({
    required super.versions,
    required super.estimates,
    required super.assignments,
    required super.clock,
  });

  static bool failing = false;

  @override
  Future<List<RecipeVersion>> ofRecipe(String recipeId) => failing
      ? Future.error(StateError('not readable'))
      : super.ofRecipe(recipeId);
}

void main() {
  testWidgets('F11: renaming only keeps the estimate that arrived and the '
      'change of another member, and asks the AI nothing', (tester) async {
    final edit = await openEditor(
      tester,
      versions: [haehnchen(estimated: false)],
      choose: 'v-haehnchen',
    );
    await edit.next();
    expect(edit.saveSheet, findsOneWidget);
    await edit.typeSaveName('Hähnchen-Pfanne');

    // Meanwhile the estimate arrives and another member changes a line.
    final other = haehnchen(
      lines: ['400 g Hähnchenhack', ...haehnchenLines.skip(1)],
    );
    await tester.runAsync(() => edit.app.versions.save(other));
    await tester.runAsync(edit.app.settle);

    final estimateCalls = edit.app.estimates.calls;
    final assignmentCalls = edit.app.assignments.calls;
    await edit.tapLabel('„Mit Hähnchenhack“ ändern');

    final saved = (await edit.stored()).single;
    expect(saved.name, 'Hähnchen-Pfanne');
    expect(saved.ingredients.first, '400 g Hähnchenhack');
    expect(saved.estimate, isNotNull);
    expect(edit.app.estimates.calls, estimateCalls);
    expect(edit.app.assignments.calls, assignmentCalls);
  });

  testWidgets('F12: reading the Fassungen fails after "Weiter": a message '
      'shows', (tester) async {
    _FlakyService.failing = false;
    final edit = await openEditor(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
      extraOverrides: [
        recipeVersionServiceProvider.overrideWith(
          (ref) => _FlakyService(
            versions: ref.watch(recipeVersionRepositoryProvider),
            estimates: ref.watch(recipeEstimateServiceProvider),
            assignments: ref.watch(recipeAssignmentServiceProvider),
            clock: ref.watch(clockProvider),
          ),
        ),
      ],
    );
    await edit.setAmount(0, '400');
    _FlakyService.failing = true;
    addTearDown(() => _FlakyService.failing = false);

    await edit.next();

    expect(find.byType(AppSnackBarView), findsOneWidget);
    expect(
      find.text('Wir konnten die Fassung nicht speichern.'),
      findsOneWidget,
    );
    expect(edit.saveSheet, findsNothing);
  });

  testWidgets('F12: a double tap on "Weiter" opens one sheet', (tester) async {
    final edit = await openEditor(tester);
    await edit.setAmount(0, '400');

    final next = find.text('Weiter');
    await tester.tap(next);
    await tester.tap(next, warnIfMissed: false);
    await edit.pump();

    expect(edit.saveSheet, findsOneWidget);
  });
}
