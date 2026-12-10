import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/device/screen_wake_lock.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/diary/presentation/diary_inventory_food_picker.dart';
import 'package:yamt/features/inventory/data/cooked_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_repository.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../kochmodus/presentation/kochmodus_page_harness.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'k16_household_access_lost_harness.dart';

/// What the Kochbuch and the shopping list read besides the Vorrat.
List<Override> _otherData() => [
  clockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 12)),
  cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
  preparedMealTemplateRepositoryProvider.overrideWithValue(
    FakePreparedMealTemplateRepository(),
  ),
  kitchenUtensilRepositoryProvider.overrideWithValue(
    FakeKitchenUtensilRepository(),
  ),
  plannedEntryRepositoryProvider.overrideWithValue(
    FakePlannedEntryRepository(),
  ),
  shoppingListRepositoryProvider.overrideWithValue(
    FakeShoppingListRepository(),
  ),
  shoppingShelfChoiceRepositoryProvider.overrideWithValue(
    FakeShoppingShelfChoiceRepository(),
  ),
];

/// A food name anywhere in the text of the screen, rich text included.
Finder _word(String food) => find.textContaining(food, findRichText: true);

final Finder _title = find.text('Nicht mehr im Haushalt');
final Finder _body = find.text(
  'Du hast keinen Zugang mehr zum geteilten Haushalt. '
  'Wir zeigen dir wieder deinen eigenen Haushalt.',
);
final Finder _ok = find.text('OK');

void _expectNoDialog() {
  expect(_title, findsNothing);
  expect(_body, findsNothing);
}

/// One screen that reads the Vorrat.
class _Screen {
  const new({
    required this.name,
    required this.open,
    required this.ownWords,
    required this.retry,
    this.sharedWord = true,
  });

  final String name;

  /// Opens the screen in the app with the shared household shown.
  final Future<K16App> Function(
    WidgetTester tester, {
    required SharedVorrat shared,
  })
  open;

  /// What my own Vorrat shows on the screen.
  final List<String> ownWords;

  /// The text of the retry button of this screen.
  final String retry;

  /// Whether the screen shows "Hafermilch" while the shared household is
  /// the shown one.
  final bool sharedWord;
}

Future<K16App> _openSimple(
  WidgetTester tester,
  Widget page, {
  required SharedVorrat shared,
  bool mealInPot = false,
  bool skyrAlmostEmpty = false,
  AppPreferences? preferences,
  List<Override> more = const [],
}) => K16App.pump(
  tester,
  page,
  shared: shared,
  mealInPot: mealInPot,
  skyrAlmostEmpty: skyrAlmostEmpty,
  preferences: preferences,
  more: more,
);

final _screens = <_Screen>[
  _Screen(
    name: 'the Vorrat page',
    open: (tester, {required shared}) =>
        _openSimple(tester, const InventoryPage(), shared: shared),
    ownWords: const ['Skyr', 'Linsensuppe'],
    retry: 'Erneut versuchen',
  ),
  _Screen(
    name: 'the diary quick-eat Vorrat picker',
    open: (tester, {required shared}) => _openSimple(
      tester,
      const DiaryInventoryFoodPickerSheet(),
      shared: shared,
    ),
    ownWords: const ['Skyr', 'Linsensuppe'],
    retry: 'Erneut versuchen',
  ),
  _Screen(
    name: 'the Kochbuch overview',
    open: (tester, {required shared}) => _openSimple(
      tester,
      const CookbookPage(),
      shared: shared,
      mealInPot: true,
      more: _otherData(),
    ),
    ownWords: const ['Linsensuppe'],
    retry: 'Erneut versuchen',
    sharedWord: false,
  ),
  _Screen(
    name: 'the shopping suggestions from the Vorrat',
    open: (tester, {required shared}) async {
      final app = await _openSimple(
        tester,
        const InventoryShoppingListPage(),
        shared: shared,
        skyrAlmostEmpty: true,
        more: _otherData(),
      );
      await tester.tap(find.byKey(ShoppingListPageKeys.suggestionsTab));
      await app.settle(tester);
      return app;
    },
    ownWords: const ['Skyr'],
    retry: 'Vorschläge erneut laden',
  ),
  _Screen(
    name: 'Kochmodus',
    open: (tester, {required shared}) async {
      final harness = await KochmodusCookingHarness.open();
      addRecipe(harness, kochmodusRecipe());
      // "Quark" is eaten from the pack "Skyr" of the own Vorrat.
      await tester.runAsync(
        () => harness.cook.start(
          buildCookRun(
            step: CookRunStep.cook,
            pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
            lines: [
              textLine(
                'line-0',
                '100 g Quark',
                settlement: assigned({'own-skyr': 100}),
              ),
            ],
          ),
        ),
      );
      return await _openSimple(
        tester,
        const KochmodusPage.run(runId: 'recipe-t1'),
        shared: shared,
        preferences: harness.preferences,
        more: [
          firebaseAuthProvider.overrideWithValue(
            FakeSignedInAuth(
              FakeSignedInUser(kochmodusTestUserId, displayName: 'Ada'),
            ),
          ),
          clockProvider.overrideWithValue(() => harness.now),
          cookRunRepositoryProvider.overrideWithValue(harness.cook.runs),
          cookedMealRepositoryProvider.overrideWithValue(harness.cook.meals),
          preparedMealTemplateRepositoryProvider.overrideWithValue(
            harness.cook.templates,
          ),
          kitchenUtensilRepositoryProvider.overrideWithValue(harness.utensils),
          localNotificationsProvider.overrideWithValue(harness.notifications),
          voiceSearchServiceProvider.overrideWithValue(harness.voice),
          screenWakeLockProvider.overrideWithValue(
            ScreenWakeLock(toggle: ({required on}) async {}),
          ),
        ],
      );
    },
    ownWords: const ['Skyr'],
    retry: 'Erneut versuchen',
    sharedWord: false,
  ),
];

void main() {
  group('K16: the server confirms that my membership ended', () {
    for (final screen in _screens) {
      testWidgets('K16: ${screen.name} shows my own Vorrat, no Hafermilch and '
          'no retry error', (tester) async {
        final app = await screen.open(tester, shared: SharedVorrat.loads);
        if (screen.sharedWord) {
          expect(_word('Hafermilch'), findsWidgets);
        }
        expect(app.shownHousehold, sharedHouseholdId);

        await app.endMembership(tester);

        expect(app.shownHousehold, ownHouseholdId);
        for (final word in screen.ownWords) {
          expect(_word(word), findsWidgets);
        }
        expect(_word('Hafermilch'), findsNothing);
        expect(find.text(screen.retry), findsNothing);
      });
    }

    testWidgets('K16: the dialog shows once with title, body and "OK", on '
        'the screen I am on', (tester) async {
      final app = await _openSimple(
        tester,
        const InventoryPage(),
        shared: SharedVorrat.loads,
      );
      _expectNoDialog();

      await app.endMembership(tester);

      expect(_title, findsOne);
      expect(_body, findsOne);
      expect(_ok, findsOne);
      expect(find.byType(InventoryPage), findsOne);
    });

    testWidgets('K16: "OK" closes the dialog, I stay on the screen, and '
        'reopening the screen does not show it again', (tester) async {
      final app = await K16App.pump(
        tester,
        const InventoryPage(),
        otherScreen: (_) => const Scaffold(body: InventoryPage()),
      );
      await app.endMembership(tester);
      expect(_title, findsOne);

      await tester.tap(_ok);
      await app.settle(tester);

      _expectNoDialog();
      expect(find.byType(InventoryPage), findsOne);
      expect(_word('Skyr'), findsWidgets);

      app.router.go('/other');
      await app.settle(tester);
      _expectNoDialog();
      expect(_word('Skyr'), findsWidgets);
      app.router.go('/');
      await app.settle(tester);
      _expectNoDialog();
      expect(_word('Skyr'), findsWidgets);
    });

    testWidgets('K16: the dialog also shows on a screen without a Vorrat, '
        'like the diary', (tester) async {
      final app = await K16App.pump(tester, const Center(child: Text('Heute')));

      await app.endMembership(tester);

      expect(_title, findsOne);
      expect(_body, findsOne);
      expect(_ok, findsOne);
      expect(find.text('Heute'), findsOne);
    });
  });

  group('K16: not confirmed by the server: no dialog and no switch', () {
    for (final screen in _screens) {
      testWidgets('K16: ${screen.name}: a load fails with no connection, so '
          'the error with retry shows and the shared household stays', (
        tester,
      ) async {
        final app = await screen.open(tester, shared: SharedVorrat.unavailable);

        expect(find.text(screen.retry), findsWidgets);
        expect(_word('Hafermilch'), findsNothing);
        _expectNoDialog();
        expect(app.shownHousehold, sharedHouseholdId);
      });

      testWidgets('K16: ${screen.name}: a load is refused for lack of access '
          'without a membership end, so the error with retry shows and '
          'there is no switch', (tester) async {
        final app = await screen.open(tester, shared: SharedVorrat.denied);

        expect(find.text(screen.retry), findsWidgets);
        _expectNoDialog();
        expect(app.shownHousehold, sharedHouseholdId);
        for (final word in screen.ownWords) {
          expect(_word(word), findsNothing);
        }
      });
    }

    testWidgets('K16: the membership entry is missing only in the offline '
        'copy, so no dialog and the shared household stays', (tester) async {
      final app = await K16App.pump(
        tester,
        const InventoryPage(),
        endSeenOnlyInOfflineCopy: true,
      );

      await app.endMembership(tester);

      _expectNoDialog();
      expect(app.shownHousehold, sharedHouseholdId);
      expect(_word('Hafermilch'), findsWidgets);
      expect(_word('Skyr'), findsNothing);
    });
  });

  group('K16: I leave the household myself on this device', () {
    testWidgets('K16: no dialog, and my own Vorrat shows', (tester) async {
      final app = await K16App.pump(tester, const InventoryPage());
      expect(_word('Hafermilch'), findsWidgets);

      await app.leaveMyself(tester);

      _expectNoDialog();
      expect(app.shownHousehold, ownHouseholdId);
      expect(_word('Skyr'), findsWidgets);
      expect(_word('Hafermilch'), findsNothing);
    });
  });
}
