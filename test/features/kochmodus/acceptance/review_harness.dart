// Shared setup of the tests that follow the review findings of #1028: the
// page "Vorbereiten" over a household whose cook run repository a test may
// replace (`ReviewPage`), the page "Für dieses Kochen ändern" next to it, and
// a cook run repository that fails on demand.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_cooking_edit_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'vorbereiten_harness.dart';

/// A cook run repository over the household's own whose changes fail while
/// [fails] is true, as when the server refuses.
class FailingRuns extends CookRunRepository {
  new(KochmodusCookingHarness harness)
    : super(
        scope: (
          householdId: 'h1',
          firestore: harness.cook.firestore,
          cipher: harness.cook.cipher,
        ),
      );

  /// Whether a change fails now.
  bool fails = false;

  @override
  Future<CookRun> mutate(String id, CookRun Function(CookRun run) change) {
    if (fails) return Future.error(StateError('refused'));
    return super.mutate(id, change);
  }
}

/// The pages of one cooking of recipe `t1` over one router: the stub home,
/// "Vorbereiten" and "Für dieses Kochen ändern". The test pushes the page it
/// wants and pops back to the home.
class ReviewPage {
  new _(this.tester, this.harness, this.runs);

  /// Opens the home. The cooking [run] is stored first when given; the
  /// recipe has the lines of [run] (else [ingredients]); [stock] fills the
  /// Vorrat. With [failing] the page reads and writes through [runs].
  static Future<ReviewPage> open(
    WidgetTester tester, {
    CookRun? run,
    List<String> ingredients = const ['500 g Hackfleisch', '200 g Karotten'],
    List<InventoryItem> stock = const [],
    bool failing = false,
  }) async {
    final harness = await KochmodusCookingHarness.open();
    final runs = failing ? FailingRuns(harness) : null;
    harness.runsOverride = runs;
    addRecipe(
      harness,
      kochmodusRecipe(
        ingredients: run == null
            ? ingredients
            : [for (final line in run.lines) line.text],
        steps: const ['Alles zugeben.'],
      ),
    );
    await harness.stock(tester, stock);
    if (run != null) await harness.store(tester, run);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 3000);
    addTearDown(tester.view.reset);
    final page = ReviewPage._(tester, harness, runs);
    await page._pump();
    return page;
  }

  /// The widget tester.
  final WidgetTester tester;

  /// The household and the app.
  final KochmodusCookingHarness harness;

  /// The failing repository, when asked for.
  final FailingRuns? runs;

  Future<void> _pump() async {
    final router = GoRouter(
      initialLocation: AppRoutes.homeInventoryTemplates,
      routes: [
        GoRoute(
          path: AppRoutes.homeInventoryTemplates,
          builder: (context, state) => const Scaffold(key: homeKey),
        ),
        GoRoute(
          path: AppRoutes.homeCook,
          builder: (context, state) =>
              KochmodusAssignPage(recipeId: state.pathParameters['recipeId']!),
        ),
        GoRoute(
          path: AppRoutes.homeCookRunEdit,
          builder: (context, state) =>
              KochmodusCookingEditPage(runId: state.pathParameters['runId']!),
        ),
      ],
    );
    harness.router = router;
    addTearDown(router.dispose);
    final container = ProviderContainer(overrides: harness.overrides);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
  }

  /// Opens "Vorbereiten" of the recipe.
  Future<void> openAssign() async {
    unawaited(harness.router.push<void>(AppRoutes.homeCookPath('t1')));
    await harness.idle(tester);
  }

  /// Opens "Für dieses Kochen ändern" of the cooking.
  Future<void> openEdit([String runId = vorbereitenRunId]) async {
    unawaited(harness.router.push<void>(AppRoutes.homeCookRunEditPath(runId)));
    await harness.idle(tester);
    await tester.pumpAndSettle();
  }

  /// The card of the line that is asked.
  Finder get card => find.byKey(KochmodusAssignStep.cardKey);

  /// The row of the line [lineId].
  Finder row(String lineId) =>
      find.byKey(KochmodusIngredientRow.rowKey(lineId));

  /// The sheet that is open, if any.
  Finder get sheet => find.byType(BottomSheet);

  /// The texts below [of], white space joined to one blank.
  String flat(Finder of) => [
    for (final rich in tester.widgetList<RichText>(
      find.descendant(of: of, matching: find.byType(RichText)),
    ))
      rich.text.toPlainText().replaceAll(RegExp(r'\s+'), ' ').trim(),
  ].join(' ');

  /// All texts on screen.
  String get screen => flat(find.byType(MaterialApp));

  /// Taps [target] and lets the writes land.
  Future<void> tap(Finder target) async {
    await tester.tap(target.first);
    await harness.idle(tester);
    await tester.pumpAndSettle();
  }

  /// Taps the action [text] in the open sheet.
  Future<void> tapInSheet(String text) async {
    final target = find.descendant(of: sheet, matching: find.text(text));
    expect(target, findsOneWidget, reason: 'Expected "$text" in the sheet.');
    await tap(target);
  }

  /// The cooking as stored.
  Future<CookRun> stored() => harness.storedRun(tester, vorbereitenRunId);
}
