import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../inventory/support/live_list_fakes.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'kochmodus_cooking_harness.dart';

/// The cooking page offers "Erneut versuchen" when a list it needs failed.
/// Driven through the repositories only.
void main() {
  Future<void> expectRetryCures(
    WidgetTester tester,
    void Function(
      FlakyInventoryItemRepository items,
      FlakyCookRunRepository runs,
      bool failing,
    )
    setFailing,
  ) async {
    final harness = await KochmodusCookingHarness.open();
    final items = FlakyInventoryItemRepository();
    final runs = FlakyCookRunRepository(runs: [buildCookRun()]);
    harness.runsOverride = runs;
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        // The Vorrat of this page is the flaky one.
        for (final override in harness.overrides)
          if (override.origin != inventoryItemRepositoryProvider) override,
        inventoryItemRepositoryProvider.overrideWithValue(items),
      ],
    );
    addTearDown(container.dispose);
    setFailing(items, runs, true);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const Scaffold()),
        GoRoute(
          path: '/cook',
          builder: (context, state) =>
              const KochmodusPage.run(runId: 'recipe-t1'),
        ),
      ],
    );
    addTearDown(router.dispose);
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
    unawaited(router.push<void>('/cook'));
    await harness.idle(tester);
    await tester.pumpAndSettle();

    expect(find.text('Wir konnten das Kochen nicht laden.'), findsOneWidget);
    setFailing(items, runs, false);
    await tester.tap(find.text('Erneut versuchen'));
    await harness.idle(tester);

    expect(find.text('Wir konnten das Kochen nicht laden.'), findsNothing);
    expect(find.text('Erneut versuchen'), findsNothing);
  }

  testWidgets('retry loads the cooking after the Vorrat failed', (
    tester,
  ) async {
    await expectRetryCures(tester, (items, runs, failing) {
      items.failing = failing;
    });
  });

  testWidgets('retry loads the cooking after the cook runs failed', (
    tester,
  ) async {
    await expectRetryCures(tester, (items, runs, failing) {
      runs.failing = failing;
    });
  });
}
