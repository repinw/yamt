import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_running_section.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K38 (changed 2026-12-24, phone test bug): a look at "Utensilien" or
// "Bereitlegen" during the steps counted as going back before the steps, so
// "Weiter" opened "Bereitlegen" and the card said "Utensilien wählen" with a
// pot already chosen.
// The photo of the cooking asks the platform for a folder, and the cleanup
// timer of the image cache must run out before the test ends.
void photoTest(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) async {
      allowPhotos(tester);
      await body(tester);
      await drainImageCache(tester);
    });

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The card of the stored cooking under "Läuft" in the Kochbuch, as text.
  Future<List<String>> cardTexts(WidgetTester tester) async {
    final run = await stored(tester, harness);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: SingleChildScrollView(
              child: CookbookRunningSection(
                runs: [
                  CookbookRun(
                    run: run,
                    startedByMe: true,
                    nextTimer: run.timers.firstOrNull,
                  ),
                ],
                openMeals: const [],
                onContinueMeal: (_) {},
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [clockProvider.overrideWithValue(() => kochmodusTestStart)],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        text.data ?? text.textSpan?.toPlainText() ?? '',
    ];
  }

  bool says(List<String> texts, String start) =>
      texts.any((text) => text.startsWith(start));

  group('K38: a look at Utensilien or Bereitlegen during the steps', () {
    for (final label in ['Utensilien', 'Bereitlegen']) {
      photoTest('K38: step 3, then "$label", left there: "Weiter" opens '
          'step 3, the card says "Kochen", not "Utensilien wählen"', (
        tester,
      ) async {
        await openExample(tester, harness, at: 2, width: 1600);
        await tapPlace(tester, harness, label);

        final run = await stored(tester, harness);
        expect(run.step, CookRunStep.cook, reason: 'no step back is stored');
        expect(run.guideStep, 2);
        final texts = await cardTexts(tester);
        expect(says(texts, 'Utensilien wählen'), isFalse);
        expect(says(texts, 'Kochen'), isTrue);

        await reopenExample(tester, harness, width: 1600);

        expect(onStep(3), findsOneWidget);
      });
    }

    photoTest('K38: step 3, "Utensilien", "Großer Topf" chosen too, '
        '"Weiter · Kochen": step 3 again, both pots (K33), the card says '
        '"Kochen"', (tester) async {
      await openExample(tester, harness, at: 2, width: 1600);
      await tapPlace(tester, harness, 'Utensilien');
      await tapText(tester, harness, 'Großer Topf');

      await tapText(tester, harness, 'Weiter · Kochen');

      expect(onStep(3), findsOneWidget);
      expect(await storedPots(tester, harness), ['pan', 'topf']);
      final run = await stored(tester, harness);
      expect(run.step, CookRunStep.cook);
      expect(run.guideStep, 2);
      final texts = await cardTexts(tester);
      expect(says(texts, 'Utensilien wählen'), isFalse);
      expect(says(texts, 'Kochen'), isTrue);
    });

    photoTest('K38: with a timer running, the card still says "Kochen · '
        'Timer bis" after a look at Utensilien', (tester) async {
      final timer = CookTimer(
        id: 't-1',
        label: 'Schritt 4',
        endsAt: kochmodusTestStart.add(const Duration(minutes: 2)),
        deviceId: 'dev-1',
      );
      await openExample(tester, harness, at: 3, timers: [timer]);
      await tapPlace(tester, harness, 'Utensilien');

      final texts = await cardTexts(tester);

      expect(says(texts, 'Kochen · Timer bis'), isTrue);
      expect(says(texts, 'Utensilien wählen'), isFalse);
    });

    photoTest('K38: Utensilien before any step was open: the card says '
        '"Utensilien wählen" and "Weiter" opens Bereitlegen', (tester) async {
      await openExample(tester, harness, step: CookRunStep.pots, width: 1600);
      await tapPlace(tester, harness, 'Utensilien');

      final texts = await cardTexts(tester);
      expect(says(texts, 'Utensilien wählen'), isTrue);

      await reopenExample(tester, harness, width: 1600);

      expect(onMise, findsOneWidget);
    });

    photoTest('K38: Portionen: the card and "Weiter" are as today', (
      tester,
    ) async {
      await openExample(tester, harness, step: CookRunStep.portion);

      final texts = await cardTexts(tester);
      expect(says(texts, 'Portionieren'), isTrue);

      await reopenExample(tester, harness, width: 1600);

      expect(onPortions, findsOneWidget);
    });
  });
}
