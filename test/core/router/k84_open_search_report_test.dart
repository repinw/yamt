// K84 (#940): when sign-in, the data key, the version check or the calorie
// goal reports something in the background and the app does not have to go
// anywhere else, every open page stays as it is, and the result of a search
// still goes where it was asked for. Driven through the REAL app router
// (appRouterProvider) in German.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/onboarding/data/'
    'calorie_goal_onboarding_preferences.dart';
import 'package:yamt/features/onboarding/provider/'
    'calorie_goal_onboarding_completed_provider.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../features/inventory/acceptance/eat_dock_handles.dart'
    show eatDockNumberKey;
import '../../features/product_search_hub/acceptance/collect_scenario.dart'
    show barOf, collect, essen, openList, phoneBack, settle;
import '../../features/product_search_hub/acceptance/generic_scenario.dart'
    show serverApfel, serverWith;
import '../../features/product_search_hub/acceptance/replace_sheet_support.dart'
    show replaceSheetKey, tapGenericRow, tapQuestionErsetzen;
import '../../features/product_search_hub/acceptance/search_hub_scenario.dart'
    show
        fullLabel,
        hit,
        rowOf,
        searchFieldKey,
        searchTest,
        typeSearch,
        vorratFood;
import '../../helpers/system_back_test_utils.dart'
    show closeTestKeyboard, openTestKeyboard;
import 'open_pages_router_support.dart';

InventoryItem _banane() =>
    vorratFood('Banane', id: 'banane-1', unit: InventoryAmountUnit.piece);

String _path(RouterApp app) => app.router.state.uri.path;

Future<RouterApp> _openEssen(WidgetTester tester) async {
  final app = await pumpRealRouter(
    tester,
    hits: [
      hit('Apfel', brand: 'Vergro', nutrition: fullLabel(52)),
      hit('Banane', brand: 'Chiquita', nutrition: fullLabel(89)),
    ],
  );
  unawaited(
    app.router.push<Object?>(AppRoutes.homeProductSearchHub, extra: essen),
  );
  await settle(tester);
  expect(
    find.text('Essen suchen'),
    findsOneWidget,
    reason: 'opened from Essen',
  );
  return app;
}

void main() {
  for (final report in BackgroundReport.values) {
    final what = switch (report) {
      BackgroundReport.signInRenewed => 'the sign-in renews its key',
      BackgroundReport.dataKeyReadyAgain => 'the data key is ready again',
      BackgroundReport.calorieGoalChecked =>
        'the calorie goal is checked '
            'again',
      BackgroundReport.updateAvailable =>
        'the version check reports a '
            'newer version',
    };

    searchTest('K84: $what: the open search from Essen stays "Essen suchen", '
        'the bar keeps Apfel', (tester) async {
      final app = await _openEssen(tester);
      await typeSearch(tester, 'Apfel');
      await collect(tester, 'Vergro');
      expect(find.text('Noch etwas?'), findsOneWidget);
      expect(barOf(1), findsWidgets);

      await openList(tester, 1);
      expect(find.textContaining('Heute · Frühstück'), findsOneWidget);
      await phoneBack(tester);

      await sendReport(tester, app, report);

      expect(
        find.text('Vorrat auffüllen'),
        findsNothing,
        reason: 'never the way of the Vorrat',
      );
      expect(
        find.text('Noch etwas?'),
        findsOneWidget,
        reason: 'the empty field still asks "Noch etwas?"',
      );
      expect(barOf(1), findsWidgets, reason: 'the bar still holds Apfel');
      await openList(tester, 1);
      expect(
        find.textContaining('Heute · Frühstück'),
        findsOneWidget,
        reason: 'day and meal stay',
      );
      await phoneBack(tester);
      await typeSearch(tester, 'Banane');
      await tester.tap(
        find
            .descendant(of: rowOf('Chiquita'), matching: find.text('Chiquita'))
            .first,
      );
      await settle(tester);
      expect(
        find.text('Hinzufügen'),
        findsOneWidget,
        reason: 'a tap on Banane opens the eat page, not the Vorrat page',
      );
      expect(find.textContaining('Vorrat'), findsNothing);
    });

    searchTest('K84: $what: a search from Essen with nothing collected still '
        'says "Essen suchen", and a typed word stays', (tester) async {
      final app = await _openEssen(tester);

      await sendReport(tester, app, report);

      expect(find.text('Essen suchen'), findsOneWidget);
      expect(find.text('Vorrat auffüllen'), findsNothing);

      await typeSearch(tester, 'Banane');
      await sendReport(tester, app, report);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.text, 'Banane', reason: 'the typed word stays');
      expect(rowOf('Chiquita'), findsOneWidget);
    });

    searchTest('K84: $what: below an open eat page the search is still the '
        'search from Essen after I close the page', (tester) async {
      final app = await _openEssen(tester);
      await typeSearch(tester, 'Banane');
      await tester.tap(rowOf('Chiquita'));
      await settle(tester);
      expect(find.byKey(searchFieldKey), findsNothing, reason: 'a page opened');

      await openTestKeyboard(tester);
      await sendReport(tester, app, report);
      // The eat page opens with the keyboard on the number: the first back
      // closes only the keyboard, a second one leaves the page (K104).
      await phoneBack(tester);
      expect(
        find.byKey(eatDockNumberKey),
        findsOneWidget,
        reason: 'the first back only closes the keyboard',
      );
      await closeTestKeyboard(tester);
      await phoneBack(tester);

      expect(find.byKey(searchFieldKey), findsOneWidget);
      expect(find.text('Vorrat auffüllen'), findsNothing);
      expect(
        find.textContaining(RegExp('Essen suchen|Noch etwas')),
        findsOneWidget,
        reason: 'still the search from Essen',
      );
    });

    searchTest('K84: $what: the result of the open search still reaches the '
        'one who asked', (tester) async {
      final app = await _openEssen(tester);
      Object? result = 'never';
      var done = false;
      // A second search pushed on top of the first, as a caller asks for it.
      unawaited(
        app.router
            .push<String>(
              AppRoutes.homeProductSearchHub,
              extra: const ProductSearchHubRouteArgs.diary(),
            )
            .then((value) {
              result = value;
              done = true;
            }),
      );
      await settle(tester);

      await sendReport(tester, app, report);
      app.router.pop('picked');
      await settle(tester);

      expect(done, isTrue, reason: 'the future of push completes');
      expect(result, 'picked');
    });

    searchTest('K84: $what: the sheet "Produkt ersetzen" stays a sheet over '
        "the item's page, and \"Ersetzen\" replaces the item", (tester) async {
      final app = await pumpRealRouter(
        tester,
        off: await serverWith(
          eaten: [serverApfel],
          raw: [serverApfel],
          perWord: true,
        ),
        vorrat: [_banane()],
      );
      app.openItemPage(_banane());
      await settle(tester);
      final replace = find.byKey(const Key('eat_item_action_replace'));
      await tester.ensureVisible(replace);
      await tester.tap(replace);
      await settle(tester);
      expect(find.byKey(replaceSheetKey), findsOneWidget);

      await sendReport(tester, app, report);

      expect(
        find.byKey(replaceSheetKey),
        findsOneWidget,
        reason: 'still the sheet, not a full page',
      );
      await tapGenericRow(tester, 'Apfel');
      await tapQuestionErsetzen(tester);
      expect(find.byKey(replaceSheetKey), findsNothing);
      expect(
        [for (final item in app.vorrat.items) item.name],
        ['Apfel'],
        reason: 'Banane became Apfel',
      );
    });
  }

  group('K84 counter-checks: these still lead at once to their own page', () {
    searchTest('K84: signed out: the sign-in page, as today', (tester) async {
      final app = await _openEssen(tester);
      await app.auth.signOut();
      await settle(tester);
      await settle(tester);
      expect(_path(app), AppRoutes.calorieGoalSetup);
    });

    searchTest('K84: an update is needed: the update page, as today', (
      tester,
    ) async {
      final app = await _openEssen(tester);
      app.update.add(const AppUpdateRequired());
      await settle(tester);
      expect(_path(app), AppRoutes.updateRequired);
    });

    searchTest('K84: the data key is missing: its page, as today', (
      tester,
    ) async {
      final app = await _openEssen(tester);
      app.dataKey.fails = true;
      app.container.invalidate(userDataKeySessionProvider);
      await settle(tester);
      await settle(tester);
      expect(_path(app), AppRoutes.dataKey);
    });

    searchTest('K84: the calorie goal is not done: the setup page, as today', (
      tester,
    ) async {
      final app = await _openEssen(tester);
      await calorieGoalOnboardingCompletion
          .forUser(routerUserId)
          .set(app.container.read(appPreferencesProvider), on: false);
      app.container.invalidate(calorieGoalOnboardingCompletedProvider);
      await settle(tester);
      await settle(tester);
      expect(_path(app), AppRoutes.calorieGoalSetup);
    });
  });
}
