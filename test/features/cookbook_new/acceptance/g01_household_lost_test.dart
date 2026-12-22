// G1 of lib/features/cookbook_new/CRITERIA.md next to K16 of
// lib/features/inventory/CRITERIA.md: I lose the shared household while the
// "Gekocht" page of a meal from its Vorrat is open. The page does not close
// by itself, shows no second notice, and the household dialog stays until
// "OK". The meals come through the real household key chain.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/screen_wake_lock.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../inventory/acceptance/k16_household_access_lost_harness.dart';
import 'g01_real_chain_harness.dart';
import 'g01_reread_harness.dart';

final Finder _dialog = find.text('Nicht mehr im Haushalt');

void main() {
  testWidgets('G1/K16: I lose the shared household on "Gekocht": the page '
      'stays, no second notice, the dialog stays until "OK"', (tester) async {
    final app = await K16App.pump(
      tester,
      const Scaffold(body: Text('Heute')),
      sealedMeals: true,
      otherScreen: (_) => const CookedMealPage(mealId: 'pot-1'),
      more: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          FakePreparedMealTemplateRepository(),
        ),
        inventoryActivityEventRepositoryProvider.overrideWithValue(
          FakeActivityRepository(),
        ),
        inventoryActivityActorProvider.overrideWithValue(null),
        screenWakeLockProvider.overrideWithValue(
          ScreenWakeLock(toggle: ({required on}) async {}),
        ),
        kitchenUtensilRepositoryProvider.overrideWithValue(
          FakeKitchenUtensilRepository([g1Utensil]),
        ),
      ],
    );

    Future<void> frames(int count, {void Function(int)? each}) async {
      for (var i = 0; i < count; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        each?.call(i);
      }
    }

    await frames(20);
    final saved = await tester.runAsync(
      () => app.container.read(preparedMealRepositoryProvider).save(g1Pot()),
    );
    expect(saved, isTrue, reason: 'the meal is in the shared Vorrat');
    unawaited(app.router.push<void>('/other'));
    await frames(20);
    expect(find.byType(CookedMealPage), findsOneWidget);
    expect(_dialog, findsNothing);

    await tester.runAsync(
      () => app.firestore
          .doc('households/$sharedHouseholdId/members/$k16UserId')
          .delete(),
    );
    var dialogSeen = false;
    // Long enough for the page's five seconds of waiting for a meal.
    await frames(
      120,
      each: (frame) {
        expect(
          find.byType(CookedMealPage),
          findsOneWidget,
          reason: 'the page stays in frame $frame',
        );
        expect(
          g1PageIsOpen(),
          isTrue,
          reason: 'the page route stays active in frame $frame',
        );
        expect(
          find.text('Mahlzeit nicht mehr im Vorrat'),
          findsNothing,
          reason: 'no second notice in frame $frame',
        );
        dialogSeen |= _dialog.evaluate().isNotEmpty;
        if (dialogSeen) {
          expect(
            _dialog,
            findsOneWidget,
            reason: 'the dialog stays until OK, frame $frame',
          );
        }
      },
    );
    expect(dialogSeen, isTrue, reason: 'the household dialog shows');

    await tester.tap(find.text('OK'));
    await frames(10);
    expect(_dialog, findsNothing);
    expect(find.byType(CookedMealPage), findsOneWidget);
  });
}
