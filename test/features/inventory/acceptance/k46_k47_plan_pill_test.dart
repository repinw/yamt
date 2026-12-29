import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_quick_entry_label.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_add_quick_eat_config.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_ai_search_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../support/prepared_meal_test_data.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../diary/support/diary_quick_entry_test_support.dart';
import 'acceptance_harness.dart';
import 'plan_days_support.dart';
import 'search_plan_support.dart';

// Source: K46 and K47 in lib/features/inventory/CRITERIA.md (#942). Only the
// visible pills are measured: how they look and read stays a phone check.
const _whenKey = Key('eat_page_when_button');

class _Voice extends Fake implements VoiceSearchService {
  @override
  bool get isListening => false;

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}

class _Photos extends Fake implements ProductPhotoRepository;

class _Estimates implements FoodEstimateRepository {
  @override
  Future<List<FoodEstimatePhoto>> loadPhotos({
    required bool fromCamera,
  }) async => const [];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async => const FoodEstimate(
    name: 'Linsensuppe',
    portionGrams: 400,
    kcalLean: 300,
    kcalRich: 400,
    per100: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 80,
      per100Fat: 2,
      per100Carbs: 10,
      per100Protein: 5,
    ),
    ingredients: [
      FoodEstimateIngredient(name: 'Linsen', grams: 100, kcal: 100),
    ],
  );
}

Rect _shape(WidgetTester tester, Finder owner) => tester.getRect(
  find.descendant(of: owner, matching: find.byType(Material)).first,
);

/// The visible pill that changes the day and meal (a box inside its tap area):
/// "Ändern" on the eat pages (K174), "Heute · Frühstück" on the quick entry.
Rect _dayPill(WidgetTester tester) => tester.getRect(
  find
      .descendant(of: find.byKey(_whenKey), matching: find.byType(DecoratedBox))
      .first,
);

void main() {
  final now = DateTime(2026, 12, 12, 8);

  /// Both pills of the open eat page are as high as each other, and each
  /// part keeps a 48 dp tap area.
  void expectSameHeight(WidgetTester tester, {bool hasArrow = true}) {
    expect(find.byKey(_whenKey), findsOneWidget);
    final day = _dayPill(tester);
    final plan = _shape(tester, planPart);
    expect(plan.height, closeTo(day.height, 0.5), reason: '"Planen" pill');
    expect(
      tester.getSize(planPart).height,
      greaterThanOrEqualTo(48),
      reason: 'tap area of "Planen"',
    );
    if (hasArrow) {
      final arrow = _shape(tester, planArrow);
      expect(arrow.height, closeTo(day.height, 0.5), reason: 'arrow pill');
      expect(arrow.height, closeTo(plan.height, 0.5));
      expect(
        tester.getSize(planArrow).height,
        greaterThanOrEqualTo(48),
        reason: 'tap area of the arrow',
      );
    }
  }

  testWidgets('K46: Vorrat item: "Planen" and arrow are as high as the day '
      'pill, 34 dp', (tester) async {
    final item = haferflocken();
    await pumpVorrat(tester, items: [item], openItemId: item.id, now: now);
    await openEatPage(tester, grams: 60);

    expectSameHeight(tester);
    expect(_dayPill(tester).height, closeTo(34, 0.5));
    expect(_shape(tester, planPart).height, closeTo(34, 0.5));
  });

  testWidgets('K46: cooked meal: "Planen" and arrow are as high as the day '
      'pill', (tester) async {
    final meal = preparedMealTestData(
      name: 'Linsencurry',
      totalPortions: 4,
      remainingPortions: 4,
    );
    await pumpVorrat(
      tester,
      items: [haferflocken()],
      openItemId: 'hafer-1',
      now: now,
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);

    expectSameHeight(tester);
  });

  testWidgets('K46: food from the search: "Planen" and arrow are as high as '
      'the day button', (tester) async {
    await openSearchFoodEatPage(tester, now: now);

    expectSameHeight(tester);
  });

  testWidgets('K46: AI estimate page: "Planen" and arrow are as high as the '
      'day button', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => unawaited(
                  pushManualProductSearchPage<Object>(
                    context: context,
                    args: ManualProductSearchRouteArgs.aiSearch(
                      item: InventoryItem.create(
                        id: 'item-1',
                        name: 'Placeholder',
                        entryDate: DateTime.utc(2026, 12, 12),
                        storeName: 'Rewe',
                        quantity: 1,
                      ),
                      initialPrompt: 'Linsensuppe',
                      showEatImmediatelyOption: true,
                      initialAction:
                          InventoryReceiptManualProductAction.addToInventory,
                      quickEatConfig: const InventoryManualAddQuickEatConfig(
                        quickEatOnly: true,
                      ),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.productSearchChildFlow,
          pageBuilder: buildManualProductSearchRoutePage,
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          foodEstimateRepositoryProvider.overrideWithValue(_Estimates()),
          productPhotoRepositoryProvider.overrideWithValue(_Photos()),
          voiceSearchServiceProvider.overrideWithValue(_Voice()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await tester.pumpAndSettle();

    expectSameHeight(tester);
  });

  group('quick entry page', () {
    late FakeCalorieLogRepository diary;
    late FakePlannedEntryRepository plans;

    setUp(() {
      diary = FakeCalorieLogRepository();
      plans = FakePlannedEntryRepository();
    });
    tearDown(() => diary.dispose());

    Future<void> openPage(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: quickEntryOverrides(diary, plans: plans, clock: () => now),
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DiaryQuickEntryPage(
                      initialLoggedAt: now,
                      initialMealType: MealType.dinner,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
    }

    void expectRoundPill(WidgetTester tester) {
      final material = tester.widget<Material>(
        find.descendant(of: planPart, matching: find.byType(Material)).first,
      );
      final height = _shape(tester, planPart).height;
      final shape = material.shape;
      final radius = switch (shape) {
        StadiumBorder() => height / 2,
        RoundedRectangleBorder(:final borderRadius) =>
          borderRadius.resolve(TextDirection.ltr).topLeft.x,
        _ => 0.0,
      };
      expect(
        radius,
        greaterThanOrEqualTo(height / 2 - 0.5),
        reason:
            'a round pill, not a box with square or slightly rounded '
            'corners (shape: $shape)',
      );
      expect(
        find.descendant(of: planPart, matching: find.byType(Icon)),
        findsOneWidget,
        reason: 'the calendar icon before "Planen"',
      );
      expect(planArrow, findsNothing);
    }

    testWidgets('K47: calories empty: round pill as high as the day button, '
        'greyed out', (tester) async {
      await openPage(tester);

      expect(tester.widget<ButtonStyleButton>(planPart).onPressed, isNull);
      expectRoundPill(tester);
      expect(
        _shape(tester, planPart).height,
        closeTo(_dayPill(tester).height, 0.5),
      );
      expect(_shape(tester, planPart).height, closeTo(34, 0.5));
    });

    testWidgets('K47: 350 kcal: round pill as high as the day button, can be '
        'tapped', (tester) async {
      await openPage(tester);
      await tester.enterText(
        find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
        '350',
      );
      await settle(tester);

      expect(tester.widget<ButtonStyleButton>(planPart).onPressed, isNotNull);
      expectRoundPill(tester);
      expect(
        _shape(tester, planPart).height,
        closeTo(_dayPill(tester).height, 0.5),
      );
      expect(_shape(tester, planPart).height, closeTo(34, 0.5));
    });
  });
}
