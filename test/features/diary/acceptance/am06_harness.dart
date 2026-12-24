// What the tests of the real eat (AM2, AM6, D2, inventory K109) share.
//
// The entry is NOT built by hand: it comes out of the completion of the
// product search hub (`eatStraightIntoDiary` and its siblings), the way a food
// from the search, a scan or a KI estimate is eaten. The diary page then
// changes or removes it, and the tests read what the stores hold afterwards:
// the entry and the Vorrat items.
//
// Only the data layer is faked. The commit store of this file really gives
// stock back and deletes entries, as the one of the app does, so that a
// stored result can be compared (the store of `direct_diary_eat_harness.dart`
// answers "no" to every restore).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/hero_sheet_page.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_entry_details_page.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../inventory/acceptance/eat_dock_handles.dart';
import '../../inventory/acceptance/eat_memory.dart';

export '../../../helpers/direct_diary_eat_harness.dart'
    show
        DirectDiaryEatApp,
        eatCombinedWithFoundFood,
        eatFromVorrat,
        eatNowResult,
        eatStraightIntoDiary,
        foundFood,
        settleDirectEat,
        startEatingStraightIntoDiary;

/// The Vorrat commit store of the app, as a fake that does what the real one
/// does: it takes stock out and gives it back, in the same step as the entry,
/// and a food that is gone from the Vorrat is skipped.
class StockCommitStore implements InventoryCalorieEntryCommitStore {
  /// A store over the fake [_vorrat] and the fake [_diary] of the app.
  StockCommitStore(this._vorrat, this._diary);

  final FakeInventoryItemRepository _vorrat;
  final FakeCalorieLogRepository _diary;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) => _write(
    entry,
    keepEntry: true,
    change: {
      for (final pending in pendingConsumptions)
        pending.itemId: (item) =>
            item.reducedBy(pending.amount, consumedAt: entry.loggedAt),
    },
    skipMissing: false,
  );

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> deleteEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) => _restore(entry, amountsByItemId, keepEntry: false);

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> saveEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) => _restore(entry, amountsByItemId, keepEntry: true);

  Future<List<InventoryCalorieEntryCommitResult>?> _restore(
    CalorieEntry entry,
    Map<String, int> amounts, {
    required bool keepEntry,
  }) => _write(
    entry,
    keepEntry: keepEntry,
    change: {
      for (final MapEntry(key: itemId, value: amount) in amounts.entries)
        itemId: (item) => item.restoredBy(amount),
    },
    skipMissing: true,
  );

  Future<List<InventoryCalorieEntryCommitResult>?> _write(
    CalorieEntry entry, {
    required bool keepEntry,
    required Map<String, InventoryItem? Function(InventoryItem)> change,
    required bool skipMissing,
  }) async {
    final items = List<InventoryItem>.of(_vorrat.items);
    final results = <InventoryCalorieEntryCommitResult>[];
    for (final MapEntry(key: itemId, value: apply) in change.entries) {
      final index = items.indexWhere((item) => item.id == itemId);
      if (index < 0) {
        if (skipMissing) continue;
        return null;
      }
      final next = apply(items[index]);
      if (next == null) return null;
      items[index] = next;
      results.add(
        InventoryCalorieEntryCommitResult(
          itemId: next.id,
          quantity: next.quantity,
          currentAmount: next.currentAmount,
        ),
      );
    }
    if (results.isNotEmpty) {
      await _vorrat.replaceItems(items);
      if (keepEntry) {
        await _diary.saveEntry(entry);
      } else {
        await _diary.deleteEntry(entry.id);
      }
    }
    return results;
  }
}

/// A Vorrat row as a test compares it: what a food of the Vorrat holds.
typedef VorratRow = ({
  String name,
  int amount,
  int quantity,
  bool neverStocked,
});

/// What the Vorrat of [app] holds now, row by row, sorted by id.
Future<List<VorratRow>> vorratRows(DirectDiaryEatApp app) async {
  final items = [...await app.vorrat.readAll()]
    ..sort((a, b) => a.id.compareTo(b.id));
  return [
    for (final item in items)
      (
        name: item.name,
        amount: item.currentAmount,
        quantity: item.quantity,
        neverStocked: item.neverStocked,
      ),
  ];
}

/// The rows of [app]'s Vorrat that hold stock of [name].
Future<List<VorratRow>> stockOf(DirectDiaryEatApp app, String name) async => [
  for (final row in await vorratRows(app))
    if (row.name == name && row.amount > 0) row,
];

/// The overrides that make the diary page work over the eat app: the memory of the eat page, and what the details page
/// reads about the user.
List<Override> detailsOverrides({EatMemory? memory}) {
  final settings = FakeCalorieSettingsRepository();
  addTearDown(settings.dispose);
  return [
    calorieSettingsRepositoryProvider.overrideWithValue(settings),
    (memory ?? EatMemory()).provide,
  ];
}

/// Pumps the eat app over [items] in the Vorrat, with the commit store of
/// this file (it restores stock), and puts [entries] into the diary.
Future<DirectDiaryEatApp> pumpRealEat(
  WidgetTester tester, {
  List<InventoryItem> items = const [],
  List<CalorieEntry> entries = const [],
  EatMemory? memory,
}) async {
  final app = await pumpDirectDiaryEat(
    tester,
    items: items,
    extraOverrides: detailsOverrides(memory: memory),
    commitStore: StockCommitStore.new,
  );
  for (final entry in entries) {
    await app.diary.saveEntry(entry);
  }
  return app;
}

/// Opens the details page of the entry [entryId] over the app [app], the way
/// a tap on the entry in the diary does, and returns the router so that a
/// test can see whether the page is still open.
Future<GoRouter> openDetailsOf(
  WidgetTester tester,
  DirectDiaryEatApp app,
  String entryId,
) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const Scaffold(body: Text('Tagebuch darunter')),
      ),
      GoRoute(
        path: AppRoutes.homeCaloriesEntryDetails,
        pageBuilder: (context, state) => HeroSheetPage<void>(
          key: state.pageKey,
          child: DiaryEntryDetailsPage(
            entryId: state.pathParameters['entryId']!,
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: app.container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await settleDirectEat(tester);
  unawaited(router.push(AppRoutes.homeCaloriesEntryDetailsPath(entryId)));
  await settleDirectEat(tester);
  expect(
    find.byType(DiaryEntryDetailsPage),
    findsOneWidget,
    reason: 'the details page of the entry is open',
  );
  return router;
}

/// Whether the details page is open.
bool detailsOpen() => find.byType(DiaryEntryDetailsPage).evaluate().isNotEmpty;

/// The only entry of the stored diary.
CalorieEntry storedEntry(DirectDiaryEatApp app) => app.diary.entries.single;

/// Types [amount] into the number of the open details page and taps the main
/// button ("Speichern").
Future<void> changeAmountTo(
  WidgetTester tester,
  String amount, {
  bool save = true,
}) async {
  await dockEnterAmount(tester, amount);
  await settleDirectEat(tester);
  if (!save) return;
  final main = find.byKey(eatDockMainButtonKey);
  await tester.ensureVisible(main);
  await tester.tap(main);
  await settleBriefly(tester);
}

/// Lets the fakes answer and the page settle, but stays well inside the 4 s
/// of a snack bar, so that a message and its "Rückgängig" are still there.
Future<void> settleBriefly(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 150));
  }
}

/// Taps the bin of the open details page.
Future<void> tapBin(WidgetTester tester) async {
  final bin = find.byKey(eatDockBinKey);
  await tester.ensureVisible(bin);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(bin);
  await settleDirectEat(tester);
}
