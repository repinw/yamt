import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_pack_eat_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../acceptance/acceptance_harness.dart';
import '../acceptance/eat_dock_handles.dart';
import '../acceptance/plan_days_support.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// Plans never write through the commit store, so it must stay unused.
class _UnusedCommitStore implements InventoryCalorieEntryCommitStore {
  @override
  Object? noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const Key _confirmKey = eatDockMainButtonKey;
const _openFlowKey = Key('plan_days_findings_open_flow');

/// Behavior of the eat page around the split button that the criteria do not
/// settle: they pin what the builder of #942 reported.
void main() {
  testWidgets('an amount the pack cannot give locks "Planen" and its arrow, so '
      'no day is picked for it', (tester) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: planToday,
    );
    // 9999 g is more than the 500 g of the pack.
    await openEatPage(tester, grams: 9999);

    expect(app.plans.plans, isEmpty);
    expect(find.byKey(eatDockNumberKey), findsOneWidget);
    expect(planPart, findsOneWidget);
    expect(planArrow, findsOneWidget);
    expect(
      tester.widget<IconButton>(planArrow).onPressed,
      isNull,
      reason: 'the arrow with the days is locked with an invalid amount',
    );
  });

  testWidgets('an amount that does not fit the pack keeps the picked days when '
      'the pack eat page opens', (tester) async {
    final pack = haferflocken();
    // Pieces without a serving size cannot be told in grams.
    final pieces = InventoryItem.create(
      id: 'pieces-1',
      name: 'Haferflocken',
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 3,
    );
    final vorrat = FakeInventoryItemRepository([pack]);
    final plans = FakePlannedEntryRepository();
    final diary = FakeCalorieLogRepository();
    addTearDown(diary.dispose);
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    when(() => user.uid).thenReturn('user-1');
    when(() => auth.currentUser).thenReturn(user);
    final container = ProviderContainer(
      overrides: [
        ...householdMembersOverrides(memberCount: 1),
        firebaseAuthProvider.overrideWithValue(auth),
        inventoryItemRepositoryProvider.overrideWithValue(vorrat),
        inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
          _UnusedCommitStore(),
        ),
        calorieLogRepositoryProvider.overrideWithValue(diary),
        plannedEntryRepositoryProvider.overrideWithValue(plans),
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        clockProvider.overrideWithValue(() => planToday),
      ],
    );
    addTearDown(container.dispose);
    container.listen(inventoryItemsControllerProvider, (_, _) {});
    final days = [
      DateTime(2026, 12, 10, 12),
      DateTime(2026, 12, 12, 12),
      DateTime(2026, 12, 14, 12),
    ];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: FilledButton(
                key: _openFlowKey,
                onPressed: () => InventoryPackEatFlow.eat(
                  context,
                  from: pieces,
                  pack: pack,
                  request: InventoryItemEatRequest(
                    inventoryAmount: 2,
                    loggedAt: days.first,
                    mealType: MealType.lunch,
                    isPlan: true,
                    planDays: days,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);

    await tester.tap(find.byKey(_openFlowKey));
    await settle(tester);
    // The amount does not convert, so the pack's own eat page opens.
    expect(find.byKey(eatDockNumberKey), findsOneWidget);
    await tester.tap(find.byKey(_confirmKey));
    await settle(tester);

    expect(
      plans.plans,
      hasLength(3),
      reason: 'the three picked days are dropped when the pack page opens',
    );
  });
}
