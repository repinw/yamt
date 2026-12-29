// I1 (diary, #967), the rows besides the straight eating of
// i01_entry_icons_test.dart: an entry, a plan, a copy, a food of a combined
// entry and the Vorrat picker show the drawing `banane` and send nothing.
//
// Where a tap path through the page is too long, the test starts from stored
// data and lets the production code do what the row names (copying, eating
// the plan). Not reached through the page: "plan it for tomorrow" from a
// Vorrat item (the planning flow starts at a picker with several steps); the
// plan is stored with its icon instead, and the copy and the eating of it
// are done by the app.
//
// Red for the right reason: no row shows a drawn icon and nothing carries
// an icon along today. The file does not compile until the builder adds
// `AppItemPicture.iconKey`, `itemIconHttpClientProvider` and the `icon`
// fields.
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/diary_inventory_food_picker.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_copy_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

FirebaseAuth _signedInAuth() {
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final auth = _MockFirebaseAuth();
  when(() => auth.currentUser).thenReturn(user);
  return auth;
}

/// The diary account with the fake icon server, which would answer for
/// every name: a name that goes out shows in `server.askedNames`.
class _Account extends DiaryAcceptanceHarness {
  new() : super(now: DateTime(2026, 11, 18, 12)) {
    server = FakeItemIconServer(answers: {'Banane': 'banane'});
  }

  late final FakeItemIconServer server;

  /// The home shell (`pumpHome`) brings its own Vorrat, meal and sign-in
  /// fakes; a second override of the same provider is an error.
  bool inHomeShell = false;

  @override
  List<Override> overrides() => [
    ...super.overrides(),
    iconServerOverride(server),
    if (!inHomeShell) ...[
      inventoryItemRepositoryProvider.overrideWithValue(
        FakeInventoryItemRepository(const []),
      ),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      firebaseAuthProvider.overrideWithValue(_signedInAuth()),
    ],
    inventoryActivityEventRepositoryProvider.overrideWithValue(
      NoActivityEvents(),
    ),
  ];
}

CalorieEntry _banana(String id, {required DateTime at}) => CalorieEntry.create(
  id: id,
  userId: 'user-1',
  name: 'Banane',
  mealType: MealType.lunch,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 90,
  per100Protein: 1,
  per100Carbs: 20,
  per100Fat: 0,
  loggedAt: at,
  createdAt: at,
  updatedAt: at,
);

/// Opens the diary with the view "Liste" of "Essensliste": since #1015 a new
/// install shows "Balken" (M3), and the rows below are the ones of "Liste".
Future<void> _pumpAsList(_Account account, WidgetTester tester) async {
  await saveLayout(
    account,
    tiles: [place(DiaryTileIds.entries, mode: DiaryTileModes.list)],
  );
  await account.pumpDiary(tester);
}

/// Ends the clean-up timer of the image cache, so that no timer outlives the
/// test.
Future<void> _endImageTimers(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(minutes: 11));
}

void _expectNothingSent(_Account account) {
  expect(
    account.server.askedNames,
    isEmpty,
    reason: 'The icon comes with the entry; nothing goes to the server.',
  );
}

void main() {
  testWidgets('I1: an eaten entry "Banane" shows `banane`, nothing sent', (
    tester,
  ) async {
    final account = _Account();
    await tester.runAsync(
      () => account.log.saveEntry(
        entryWithIcon(
          _banana('banana', at: DateTime(2026, 11, 18, 12)),
          'banane',
        ),
      ),
    );
    await _pumpAsList(account, tester);

    expect(
      iconIn(find.byKey(DiaryMealsSectionKeys.entryTile('banana')), 'banane'),
      findsOneWidget,
    );
    _expectNothingSent(account);
  });

  testWidgets(
    'I1: a plan "Banane" shows `banane` on its plan row, and eating the plan '
    'gives the eaten entry `banane`',
    (tester) async {
      final account = _Account();
      account.plans.plans.add(
        entryWithIcon(
          _banana('plan-banana', at: DateTime(2026, 11, 18, 12)),
          'banane',
        ),
      );
      await _pumpAsList(account, tester);

      expect(
        iconIn(
          find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan-banana')),
          'banane',
        ),
        findsOneWidget,
        reason: 'The plan row shows the icon.',
      );

      await tester.tap(
        find.byKey(DiaryMealsSectionKeys.planAcceptButton('plan-banana')),
      );
      await settle(tester);

      expect(account.log.entries, hasLength(1));
      expect(account.log.entries.single.icon?.name, 'banane');
      expect(
        iconIn(find.byType(AppSnackBarCard), 'banane'),
        findsOneWidget,
        reason: 'The message shows the picture (SB4).',
      );
      expect(
        iconOnScreen('banane'),
        findsNWidgets(2),
        reason: 'The eaten entry shows it too.',
      );
      _expectNothingSent(account);
    },
  );

  testWidgets(
    'I1: copying the entry "Banane" to another day gives the copy `banane`',
    (tester) async {
      final account = _Account();
      await tester.runAsync(
        () => account.log.saveEntry(
          entryWithIcon(
            _banana('banana', at: DateTime(2026, 11, 18, 12)),
            'banane',
          ),
        ),
      );
      await _pumpAsList(account, tester);

      await tester.tap(
        find.byKey(DiaryMealsSectionKeys.mealCopyButton(MealType.lunch)),
      );
      await settle(tester);
      final day = addLocalDays(DateTime(2026, 11, 18), 2);
      await tester.ensureVisible(find.byKey(DiaryPlanDaysGrid.dayKey(day)));
      await tester.tap(find.byKey(DiaryPlanDaysGrid.dayKey(day)));
      await tester.pump();
      await tester.ensureVisible(find.byKey(DiaryMealCopySheet.confirmKey));
      await tester.tap(find.byKey(DiaryMealCopySheet.confirmKey));
      await settle(tester);

      expect(account.plans.plans, hasLength(1), reason: 'One copy is planned.');
      expect(account.plans.plans.single.name, 'Banane');
      expect(account.plans.plans.single.icon?.name, 'banane');
      _expectNothingSent(account);
    },
  );

  testWidgets(
    'I1: "Banane" as one food of a combined entry shows `banane` when the '
    'entry opens',
    (tester) async {
      final account = _Account();
      final at = DateTime(2026, 11, 18, 12);
      // Several single foods eaten together: a bundle without a prepared
      // meal, as the app logs it.
      final combined = CalorieEntry.bundle(
        id: 'combo',
        userId: 'user-1',
        name: 'Banane, Joghurt',
        mealType: MealType.lunch,
        totalKcal: 150,
        totalProtein: 6,
        totalCarbs: 25,
        totalFat: 2,
        bundleSourcePreparedMealId: '',
        bundleConsumedPortions: 1,
        bundleTotalPortions: 1,
        bundleComponents: [
          const CalorieEntryBundleComponent(
            name: 'Banane',
            amountLabel: '1 Stück',
            totalKcal: 90,
            totalProtein: 1,
            totalCarbs: 20,
            totalFat: 0,
          ).withIcon(const ItemIcon(name: 'banane', generation: 1)),
          const CalorieEntryBundleComponent(
            name: 'Joghurt',
            amountLabel: '150 g',
            totalKcal: 60,
            totalProtein: 5,
            totalCarbs: 5,
            totalFat: 2,
          ).withIcon(const ItemIcon(name: 'joghurt', generation: 1)),
        ],
        loggedAt: at,
        createdAt: at,
        updatedAt: at,
      );
      expect(combined.isCombined, isTrue);
      await tester.runAsync(() => account.log.saveEntry(combined));
      await _pumpAsList(account, tester);

      await tester.tap(find.byKey(DiaryMealsSectionKeys.entryTile('combo')));
      await settle(tester);

      expect(iconOnScreen('banane'), findsWidgets);
      expect(iconOnScreen('joghurt'), findsWidgets);
      _expectNothingSent(account);
    },
  );

  /// An eaten lunch of two entries: "Banane" with the icon `banane` and no
  /// photo, "Käse" with a photo (it also has the icon `kaese` stored).
  Future<_Account> lunchWithAndWithoutPhoto(WidgetTester tester) async {
    // A photo is cached on disk; the cache wants a folder.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      ),
    );
    final account = _Account();
    final at = DateTime(2026, 11, 18, 12);
    final cheese = entryWithIcon(
      _banana(
        'cheese',
        at: at,
      ).copyWith(name: 'Käse', imageUrl: 'https://example.test/kaese.jpg'),
      'kaese',
    );
    await tester.runAsync(() async {
      await account.log.saveEntry(
        entryWithIcon(_banana('banana', at: at), 'banane'),
      );
      await account.log.saveEntry(cheese);
    });
    return account;
  }

  testWidgets('I1: the image row of "Balken" shows `banane` for an entry '
      'without a photo and keeps the photo of the other', (tester) async {
    final account = await lunchWithAndWithoutPhoto(tester);
    await account.pumpDiary(tester);

    final row = find.byKey(DiaryMealBarKeys.imageRow(MealType.lunch));
    expect(row, findsOneWidget, reason: 'The view "Balken" is the default.');
    expect(iconIn(row, 'banane'), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
      findsOneWidget,
      reason: 'The entry with a photo keeps it.',
    );
    _expectNothingSent(account);
    await _endImageTimers(tester);
  });

  testWidgets('I1: the page of a meal time shows `banane` for an entry '
      'without a photo and keeps the photo of the other', (tester) async {
    final account = await lunchWithAndWithoutPhoto(tester);
    account.inHomeShell = true;
    await account.pumpHome(tester);
    final heading = find.byKey(DiaryMealBarKeys.heading(MealType.lunch));
    expect(heading, findsOneWidget, reason: 'The lunch block is there.');
    await tester.ensureVisible(heading);
    // The left end of the heading, where its name stands.
    await tester.tapAt(tester.getTopLeft(heading) + const Offset(12, 12));
    await settle(tester);
    expect(
      find.byKey(DiaryMealPageKeys.eatenHeading),
      findsOneWidget,
      reason: 'The page of the meal time opened.',
    );

    expect(iconOnScreen('banane'), findsOneWidget, reason: 'On the page.');
    expect(find.byType(AppCachedNetworkImage), findsOneWidget);
    _expectNothingSent(account);
    await _endImageTimers(tester);
  });

  testWidgets('I1: "Banane" in the Vorrat picker of the diary shows '
      '`banane`, nothing sent', (tester) async {
    final server = FakeItemIconServer(answers: {'Banane': 'butter'});
    final banana = withStoredIcon(
      InventoryItem.create(
        id: 'vorrat-banane',
        name: 'Banane',
        entryDate: DateTime.utc(2026, 11),
        storeName: 'REWE',
        quantity: 1,
      ),
      'banane',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [iconServerOverride(server)],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: DiaryInventoryFoodPicker(items: [banana], meals: const []),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(
      iconIn(
        find.byKey(DiaryInventoryFoodPicker.itemKey('vorrat-banane')),
        'banane',
      ),
      findsOneWidget,
    );
    expect(iconOnScreen('butter'), findsNothing);
    expect(server.askedNames, isEmpty);
  });
}
