// The photo card on the end page of the cooking mode (K48, FF2): which
// cookings show it, that it is one card at most and stands above the
// buttons, and that "Jetzt essen" tells the eat page that the cooking asked
// already. The cooking runs through the real finish service.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_photo_origin.dart';
import 'package:yamt/features/inventory/presentation/widgets/recipe_photo_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_done_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_step.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import 'kochmodus_cooking_harness.dart';

const _pot = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 4,
  inPieces: false,
  grossWeight: 1200,
);

final _created = DateTime.utc(2026, 12, 24);

PreparedMeal _recipe({String? imageUrl, List<String>? lines}) => PreparedMeal(
  id: 't1',
  name: 'Eintopf',
  totalPortions: 4,
  remainingPortions: 0,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: _created,
  updatedAt: _created,
  components: const [],
  recipeIngredients: lines ?? const ['200 g Mehl'],
  imageUrl: imageUrl,
);

CookRunLine _flourLine() =>
    textLine('l-flour', '200 g Mehl', settlement: assigned({'flour': 200}));

CookPotChoice get _onePot =>
    CookPotsChosen(pots: const [cookPotA], inCans: false);

CookRun _recipeRun() => buildCookRun(
  step: CookRunStep.portion,
  pots: _onePot,
  steps: const [],
  meals: const [_pot],
  lines: [_flourLine()],
);

CookRun _freeRun({required bool toCookbook}) =>
    freeRun([_flourLine()], pots: _onePot).copyWith(
      step: CookRunStep.portion,
      toCookbook: toCookbook,
      meals: const [_pot],
    );

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> finish(WidgetTester tester, CookRun run) async {
    await harness.stock(tester, [stockItem('flour', 1000)]);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id);
    await tester.tap(find.byKey(KochmodusPortionStep.toStockKey));
    await harness.idle(tester);
    expect(find.byType(KochmodusDoneView), findsOneWidget);
  }

  final card = find.byKey(RecipePhotoCard.cardKey);

  group('FF2: when the end page shows the card', () {
    testWidgets('a recipe without an own photo: one card, above the buttons', (
      tester,
    ) async {
      harness.cook.templates = FakePreparedMealTemplateRepository(
        templates: [_recipe()],
      );

      await finish(tester, _recipeRun());

      expect(card, findsOneWidget);
      final cardBottom = tester.getBottomLeft(card).dy;
      expect(
        cardBottom,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(KochmodusDoneView.eatKey)).dy,
        ),
        reason: '"Jetzt essen" stands under the card',
      );
      expect(
        cardBottom,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(KochmodusDoneView.cookbookKey)).dy,
        ),
        reason: '"Zum Kochbuch" stands under the card',
      );
    });

    testWidgets('a recipe with an own photo: no card', (tester) async {
      harness.cook.templates = FakePreparedMealTemplateRepository(
        templates: [_recipe(imageUrl: 'https://example.test/own-photo.jpg')],
      );

      await finish(tester, _recipeRun());

      expect(card, findsNothing);
    });

    testWidgets('free cooking with "Ins Kochbuch": the card, for the new '
        'recipe', (tester) async {
      final run = _freeRun(toCookbook: true);

      await finish(tester, run);

      expect(card, findsOneWidget);
      final saved = harness.cook.templates.templates.single;
      expect(saved.id, 'cookbook-${run.cookingId}');
      expect(saved.hasOwnPhoto, isFalse);
    });

    testWidgets('free cooking without "Ins Kochbuch": no card', (tester) async {
      await finish(tester, _freeRun(toCookbook: false));

      expect(card, findsNothing);
      expect(harness.cook.templates.templates, isEmpty);
    });

    testWidgets('"Später" takes the card away from this page', (tester) async {
      harness.cook.templates = FakePreparedMealTemplateRepository(
        templates: [_recipe()],
      );
      await finish(tester, _recipeRun());

      await tester.tap(find.byKey(RecipePhotoCard.laterKey));
      await harness.idle(tester);

      expect(card, findsNothing);
      expect(find.byKey(KochmodusDoneView.eatKey), findsOneWidget);
    });
  });

  group('K48: "Jetzt essen" tells the eat page the cooking asked', () {
    testWidgets('the address carries cooked=true and the first meal', (
      tester,
    ) async {
      harness.cook.templates = FakePreparedMealTemplateRepository(
        templates: [_recipe()],
      );
      await finish(tester, _recipeRun());

      await tester.tap(find.byKey(KochmodusDoneView.eatKey));
      await harness.idle(tester);

      final uri = harness.inventoryUri!;
      expect(uri.path, AppRoutes.homeInventory);
      expect(
        uri.queryParameters[AppRoutes.homeInventoryAfterCookingParam],
        'true',
      );
      expect(
        uri.queryParameters[AppRoutes.homeInventoryMealParam],
        endsWith('pot-a'),
      );
    });
  });
}
