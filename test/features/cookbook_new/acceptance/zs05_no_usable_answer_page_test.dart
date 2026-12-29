// ZS5 (cookbook_new CRITERIA.md) on the recipe page: when the AI does not
// answer, or its answer cannot be used, the recipe stays saved, the page says
// that we could not estimate the values, and nothing reads 0. An old recipe
// keeps its old number (ZS3).
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_recipe_assignment_client.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/kcal_bar_handles.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

const _lines = ['200 g Nudeln', '100 g Tomaten'];
const _failed = 'Wir konnten die Nährwerte noch nicht schätzen.';

Map<String, Object?> _line(num kcal) => {
  'kcal': kcal,
  'fat': 1,
  'carbs': 2,
  'protein': 3,
  'amount': 100,
  'unit': 'g',
};

String _ok(List<Object?> lines) => jsonEncode({'status': 'ok', 'lines': lines});

typedef _Answer = Future<String?> Function(Map<String, Object?> inputs);

final Map<String, _Answer> _answers = {
  'no answer after 60 seconds': (_) => Completer<String?>().future,
  'a call that fails': (_) async => throw StateError('offline'),
  'an empty answer': (_) async => '',
  'an answer that is no JSON': (_) async => 'Gerne! Hier sind die Werte:',
  'a cut answer': (_) async => _ok([_line(700), _line(18)]).substring(0, 60),
  'one line too few': (_) async => _ok([_line(700)]),
  'a line without fat': (_) async =>
      _ok([_line(700), _line(18)..remove('fat')]),
  'a line with kcal null': (_) async =>
      _ok([_line(700), _line(18)..['kcal'] = null]),
};

PreparedMeal _recipe({RecipeEstimate? estimate}) =>
    preparedMealTestData(id: 'nudeln').copyWith(
      name: 'Testnudeln',
      totalPortions: 2,
      components: const [],
      recipeIngredients: _lines,
      recipeEstimate: estimate,
    );

/// Opens the recipe page over [answer] and waits longer than the app waits
/// for the AI.
Future<FakePreparedMealTemplateRepository> _open(
  WidgetTester tester,
  _Answer answer,
  PreparedMeal recipe,
) async {
  tester.view.physicalSize = const Size(400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final templates = FakePreparedMealTemplateRepository(templates: [recipe]);
  final shopping = FakeShoppingListRepository();
  addTearDown(shopping.dispose);
  final container = ProviderContainer(
    overrides: [
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      recipeEstimateTemplateClientProvider.overrideWithValue(answer),
      recipeAssignmentTemplateClientProvider.overrideWithValue(
        FakeRecipeAssignmentClient().request,
      ),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 29, 12)),
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser('uid-1')),
      ),
      cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
      inventoryItemRepositoryProvider.overrideWithValue(
        FakeInventoryItemRepository(const []),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RecipePage(recipeId: 'nudeln'),
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pump(const Duration(seconds: 61));
  await tester.pump(const Duration(milliseconds: 100));
  return templates;
}

void _expectNoZero() {
  final zero = RegExp(r'(^|[^\d.,])0 (kcal|g)\b');
  for (final element in find.byType(RichText).evaluate()) {
    final text = plainWords((element.widget as RichText).text.toPlainText());
    expect(zero.hasMatch(text), isFalse, reason: text);
  }
}

void main() {
  for (final MapEntry(key: name, value: answer) in _answers.entries) {
    testWidgets('ZS5: $name: the recipe stays saved, the page says we could '
        'not estimate, nothing reads 0', (tester) async {
      final templates = await _open(tester, answer, _recipe());

      expect(find.text(_failed), findsOneWidget);
      expect(find.text('Nährwerte werden geschätzt …'), findsNothing);
      expect(kcalBarsIn(), findsNothing);
      _expectNoZero();
      final saved = (await templates.watchAll().first).single;
      expect(saved.name, 'Testnudeln');
      expect(saved.recipeIngredients, _lines);
      expect(saved.totalPortions, 2);
      expect(saved.recipeEstimate, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ZS3, ZS5: $name for an old recipe: its old number stays', (
      tester,
    ) async {
      final old = RecipeEstimate(
        kcal: 675,
        protein: 41,
        carbs: 62,
        fat: 29,
        portions: 2,
        linesKey: recipeLinesKey(_lines),
        createdAt: DateTime.utc(2026, 12),
      );
      final templates = await _open(tester, answer, _recipe(estimate: old));

      expect(find.textContaining('675', findRichText: true), findsWidgets);
      expect(find.text(_failed), findsNothing);
      expect(kcalBarsIn(), findsNothing);
      _expectNoZero();
      final saved = (await templates.watchAll().first).single;
      expect(saved.recipeEstimate?.kcal, 675);
      expect(tester.takeException(), isNull);
    });
  }
}
