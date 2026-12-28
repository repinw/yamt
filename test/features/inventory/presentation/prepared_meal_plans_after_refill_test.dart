import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/prepared_meal_diary_entry.dart';

import 'package:yamt/features/inventory/presentation/controllers/prepared_meals_controller.dart';

import '../acceptance/acceptance_harness.dart';
import '../acceptance/meal_edit_harness.dart';

// Bug of the phone run 2026-12-28: a meal with two plans is changed (x, fill,
// editor, "Rückgängig") and ends complete, but its plans stay "kcal offen".
// Real PlannedEntryRepository over a fake Firestore (its writes are committed
// in the background); the clock moves on with every read, as on a phone.

late UserDataCipher _signedIn;
late FakeFirebaseFirestore _firestore;
late PlannedEntryRepository _plansRepo;

/// The plans as they were before a burst of writes, answered once to the
/// next read: on Android the plugin runs each write batch and each query get
/// on its own pool thread, so a get that starts right after an unawaited
/// commit can answer without that write.
class _HidesLastWrites extends PlannedEntryRepository {
  new({required super.dataCipher, required super.firestore, super.now})
    : super();

  bool armed = false;
  List<CalorieEntry>? _before;
  List<CalorieEntry>? _answer;

  @override
  Future<void> savePlannedEntry(CalorieEntry entry) =>
      _hiding(() => super.savePlannedEntry(entry));

  @override
  Future<CalorieEntry> updatePlannedEntry(CalorieEntry entry) =>
      _hiding(() => super.updatePlannedEntry(entry));

  Future<T> _hiding<T>(Future<T> Function() write) async {
    if (armed && _before == null) {
      _before = await super.loadPlannedEntries(
        DateTime(2026, 11, 20),
        DateTime(2026, 12, 20),
      );
    }
    final result = await write();
    _answer = _before;
    return result;
  }

  @override
  Future<List<CalorieEntry>> loadPlannedEntries(
    DateTime first,
    DateTime last,
  ) async {
    final answer = _answer;
    if (answer != null) {
      _answer = null;
      _before = null;
      // It hides exactly one burst of writes.
      armed = false;
      return answer;
    }
    return await super.loadPlannedEntries(first, last);
  }
}

/// Reads the plans at once but hands the answer over only when the hold
/// completes: a slow read that returns an old state.
class _SlowFirstRead extends PlannedEntryRepository {
  new({required super.dataCipher, required super.firestore, super.now})
    : super();

  Completer<void>? hold;
  int reads = 0;

  @override
  Future<List<CalorieEntry>> loadPlannedEntries(
    DateTime first,
    DateTime last,
  ) async {
    final plans = await super.loadPlannedEntries(first, last);
    reads += 1;
    final hold = this.hold;
    if (hold != null && reads == 1) {
      await hold.future;
    }
    return plans;
  }
}

/// Deletes the plan [doomed] right before the app writes it: later than
/// every read of the refresh.
class _DeletesBeforeWrite extends PlannedEntryRepository {
  new({required super.dataCipher, required super.firestore, super.now})
    : super();

  String? doomed;

  @override
  Future<void> savePlannedEntry(CalorieEntry entry) async {
    await _delete(entry.id);
    await super.savePlannedEntry(entry);
  }

  @override
  Future<CalorieEntry> updatePlannedEntry(CalorieEntry entry) async {
    await _delete(entry.id);
    return await super.updatePlannedEntry(entry);
  }

  Future<void> _delete(String id) async {
    if (id == doomed) {
      await deletePlannedEntry(id);
      // The delete is committed in the background.
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }
}

var _tick = 0;

DateTime _clock() =>
    acceptanceNow.add(Duration(seconds: _tick++, milliseconds: _tick));

Future<MealEditApp> _pump(
  WidgetTester tester, {
  List<int> passataGrams = const [100, 50],
  bool samePassataPack = false,
  bool slowFirstRead = false,
  bool hideLastWrites = false,
  bool deletesBeforeWrite = false,
}) async {
  _tick = 0;
  _signedIn = (
    uid: 'user-1',
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
  _firestore = FakeFirebaseFirestore();
  if (hideLastWrites) {
    _plansRepo = _HidesLastWrites(
      dataCipher: _signedIn,
      firestore: _firestore,
      now: _clock,
    );
  } else if (deletesBeforeWrite) {
    _plansRepo = _DeletesBeforeWrite(
      dataCipher: _signedIn,
      firestore: _firestore,
      now: _clock,
    );
  } else if (slowFirstRead) {
    _plansRepo = _SlowFirstRead(
      dataCipher: _signedIn,
      firestore: _firestore,
      now: _clock,
    );
  } else {
    _plansRepo = PlannedEntryRepository(
      dataCipher: _signedIn,
      firestore: _firestore,
      now: _clock,
    );
  }
  final app = await pumpMealEdit(
    tester,
    items: [
      pack('reis', 500, name: 'Reis'),
      pack('butter', 500, name: 'Butter'),
      pack('passa', 500, name: 'Test Passata'),
      if (!samePassataPack) pack('passb', 500, name: 'Test Passata'),
    ],
    rows: [
      (name: 'Reis', grams: 100, from: ['reis']),
      (name: 'Butter', grams: 100, from: ['butter']),
      (name: 'Test Passata', grams: passataGrams[0], from: ['passa']),
      (
        name: 'Test Passata',
        grams: passataGrams[1],
        from: [if (samePassataPack) 'passa' else 'passb'],
      ),
    ],
    portions: 2,
    overrides: [plannedEntryRepositoryProvider.overrideWithValue(_plansRepo)],
  );
  await _real(tester, () async {
    for (final (i, day) in [1, 2].indexed) {
      final plan = buildConsumedPreparedMealCalorieEntry(
        meal: app.meal,
        consumedPortions: 1,
        mealType: MealType.lunch,
        now: _clock,
        nextEntryId: () => 'plan-$i',
        loggedDay: DateTime(2026, 11, 25 + day),
      )!;
      await _plansRepo.savePlannedEntry(plan);
    }
  });
  await _expectComplete(tester, app, 'seed');
  return app;
}

/// Runs [body] on the real clock and lets the background commits end.
Future<void> _real(WidgetTester tester, Future<void> Function() body) async {
  await tester.runAsync(() async {
    await body();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
}

Future<List<CalorieEntry>> _plans(WidgetTester tester) async {
  late List<CalorieEntry> plans;
  await _real(tester, () async {
    plans = await _plansRepo.loadPlannedEntries(
      DateTime(2026, 11, 20),
      DateTime(2026, 12, 20),
    );
  });
  return plans;
}

/// Lets the app's background work (refresh, commits) finish.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await _real(tester, () async {});
    await settle(tester);
  }
}

/// Expects both plans, each one of the meal's two portions, to count half of
/// [mealGrams]; every food has 67 kcal, 0.2 g fat, 4 g carbs and 12 g protein
/// per 100 g.
Future<void> _expectComplete(
  WidgetTester tester,
  MealEditApp app,
  String step, {
  int mealGrams = 350,
}) async {
  final hundreds = mealGrams / 2 / 100;
  final plans = await _plans(tester);
  expect(plans, hasLength(2), reason: step);
  expect(app.meal.pendingRecipeIngredients, isEmpty, reason: '$step: meal');
  for (final plan in plans) {
    expect(plan.nutritionPending, isFalse, reason: '$step ${plan.id} pending');
    expect(
      plan.bundleComponents,
      hasLength(app.meal.components.length),
      reason: '$step ${plan.id} components',
    );
    for (final (value, per100, name) in [
      (plan.totalKcal, 67, 'kcal'),
      (plan.totalFat, 0.2, 'fat'),
      (plan.totalCarbs, 4, 'carbs'),
      (plan.totalProtein, 12, 'protein'),
    ]) {
      expect(
        value,
        closeTo(per100 * hundreds, 0.06),
        reason: '$step ${plan.id} $name',
      );
    }
  }
}

Future<void> _xOnEatPage(WidgetTester tester, MealEditApp app, int c) async {
  await openMeal(tester);
  final id = app.meal.components[c].inventoryItemId;
  final occurrence = app.meal.components
      .take(c)
      .where((component) => component.inventoryItemId == id)
      .length;
  await unassignOnDetailPage(tester, occurrence, itemId: id);
}

void main() {
  testWidgets('MP1: two quick changes, the first refresh reads slowly', (
    tester,
  ) async {
    final app = await _pump(tester, slowFirstRead: true);
    final slow = _plansRepo as _SlowFirstRead;
    final container = app.container;
    final controller = container.read(preparedMealsControllerProvider.notifier);
    final removed = app.meal.components[3];
    slow
      ..reads = 0
      ..hold = Completer<void>();
    var firstDone = false;
    var secondDone = false;
    final first = controller
        .unassignPreparedMealComponent(mealId: app.meal.id, component: removed)
        .whenComplete(() => firstDone = true);
    // The first refresh sits in its first plan read.
    for (var i = 0; i < 100 && slow.reads == 0; i++) {
      await _real(tester, () async {});
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(slow.reads, greaterThan(0), reason: 'first refresh reached a read');
    expect(firstDone, isFalse);
    final second = controller
        .fillPreparedMealPendingIngredient(
          mealId: app.meal.id,
          ingredient: removed.openRow,
          inventoryItemIds: [removed.inventoryItemId],
        )
        .whenComplete(() => secondDone = true);
    for (var i = 0; i < 100 && !secondDone; i++) {
      await _real(tester, () async {});
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(secondDone, isTrue, reason: 'the fill ends while A waits');
    expect(firstDone, isFalse, reason: 'A still waits');
    slow.hold!.complete();
    for (var i = 0; i < 100 && !firstDone; i++) {
      await _real(tester, () async {});
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(await first, isTrue);
    expect(await second, isTrue);
    await _wait(tester);
    await _expectComplete(tester, app, 'after both refreshes');
  });

  testWidgets('MP1: x on the eat page, then fill the row', (tester) async {
    final app = await _pump(tester);
    await _xOnEatPage(tester, app, 3);
    await _wait(tester);
    expect((await _plans(tester)).every((p) => p.nutritionPending), isTrue);

    await fillOpenRow(tester, '50 g Test Passata');
    await _wait(tester);

    await _expectComplete(tester, app, 'after fill');
  });

  testWidgets('MP1: x in the editor, save, then Rückgängig', (tester) async {
    final app = await _pump(tester);
    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'passb');
    await saveEditor(tester);
    await _real(tester, () async {});
    expect((await _plans(tester)).every((p) => p.nutritionPending), isTrue);

    await tapUndo(tester);
    await _wait(tester);

    await _expectComplete(tester, app, 'after undo');
  });

  testWidgets('MP1: x in the editor, save, then fill the row', (tester) async {
    final app = await _pump(tester);
    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'passb');
    await saveEditor(tester);
    await _wait(tester);

    await fillOpenRow(tester, '50 g Test Passata');
    await _wait(tester);

    await _expectComplete(tester, app, 'after fill');
  });

  testWidgets('MP1: eat page x and fill with both rows from one pack', (
    tester,
  ) async {
    final app = await _pump(tester, samePassataPack: true);
    await _xOnEatPage(tester, app, 3);
    await _wait(tester);
    await fillOpenRow(tester, '50 g Test Passata');
    await _wait(tester);
    await _expectComplete(tester, app, 'after fill');
  });

  testWidgets('MP1: editor x and undo with both rows from one pack', (
    tester,
  ) async {
    final app = await _pump(tester, samePassataPack: true);
    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'passa');
    await saveEditor(tester);
    await tapUndo(tester);
    await _wait(tester);
    await _expectComplete(tester, app, 'after undo');
  });

  testWidgets('MP1: editor x and fill with both rows from one pack', (
    tester,
  ) async {
    final app = await _pump(tester, samePassataPack: true);
    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'passa');
    await saveEditor(tester);
    await _wait(tester);
    await fillOpenRow(tester, '50 g Test Passata');
    await _wait(tester);
    await _expectComplete(tester, app, 'after fill');
  });

  testWidgets('MP1: the phone sequence, undo right after the save', (
    tester,
  ) async {
    final app = await _pump(tester);
    // 1. x on the 50 g Passata on the eat page, filled again.
    await _xOnEatPage(tester, app, 3);
    await fillOpenRow(tester, '50 g Test Passata');
    await _wait(tester);
    await _expectComplete(tester, app, 'step 1');
    await backToVorrat(tester);
    // 2. editor: first Passata 100 -> 80 g.
    await openEditor(tester);
    await openAmountField(tester, 2, name: 'Test Passata');
    await typeAmount(tester, 2, '80');
    await closeRow(tester, 2, name: 'Test Passata');
    await saveEditor(tester);
    await _wait(tester);
    // The meal stayed complete, so the plans stay as planned (MP3).
    await _expectComplete(tester, app, 'step 2');
    await backToVorrat(tester);
    // 3. eat page: x on the 80 g row, filled again.
    final eighty = app.meal.components.indexWhere((c) => c.usedAmount == 80);
    await _xOnEatPage(tester, app, eighty);
    await _wait(tester);
    // The open row asks for the recipe's 100 g again, not for the 80 g.
    await fillOpenRow(tester, '100 g Test Passata');
    await _wait(tester);
    await _expectComplete(tester, app, 'step 3');
    await backToVorrat(tester);
    // 4. editor: x on the 50 g row, save, Rückgängig at once.
    await openEditor(tester);
    final fifty = app.meal.components.indexWhere((c) => c.usedAmount == 50);
    await removeEditorRow(
      tester,
      fifty,
      itemId: app.meal.components[fifty].inventoryItemId,
    );
    await saveEditor(tester);
    await tapUndo(tester);
    await _wait(tester);
    await _expectComplete(tester, app, 'step 4 after undo');
  });

  testWidgets('MP1: an amount changed before counts in the plans too', (
    tester,
  ) async {
    final app = await _pump(tester);
    await openEditor(tester);
    await openAmountField(tester, 2, name: 'Test Passata');
    await typeAmount(tester, 2, '80');
    await closeRow(tester, 2, name: 'Test Passata');
    await saveEditor(tester);
    await _wait(tester);
    await backToVorrat(tester);

    final fifty = app.meal.components.indexWhere((c) => c.usedAmount == 50);
    await _xOnEatPage(tester, app, fifty);
    await _wait(tester);
    await fillOpenRow(tester, '50 g Test Passata');
    await _wait(tester);

    await _expectComplete(tester, app, 'after fill', mealGrams: 330);
  });

  testWidgets('MP1: Rückgängig, the meal read after the restore is stale', (
    tester,
  ) async {
    final app = await _pump(tester);
    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'passb');
    await saveEditor(tester);
    await _real(tester, () async {});
    expect((await _plans(tester)).every((p) => p.nutritionPending), isTrue);

    app.meals.staleReadAfterNextSave = true;
    await tapUndo(tester);
    await _wait(tester);

    await _expectComplete(tester, app, 'after undo');
  });

  testWidgets('MP2: x in the editor, the meal read after the save is stale', (
    tester,
  ) async {
    final app = await _pump(tester);
    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'passb');
    app.meals.staleReadAfterNextSave = true;
    await saveEditor(tester);
    await _wait(tester);

    expect(app.meal.pendingRecipeIngredients, isNotEmpty);
    for (final plan in await _plans(tester)) {
      expect(plan.nutritionPending, isTrue, reason: '${plan.id} reminder');
      expect(plan.totalKcal, 0, reason: '${plan.id} no kcal');
    }
  });

  testWidgets('MP1: x, then fill; the plan read does not see the first write', (
    tester,
  ) async {
    final app = await _pump(tester, hideLastWrites: true);
    final hiding = _plansRepo as _HidesLastWrites;
    final controller = app.container.read(
      preparedMealsControllerProvider.notifier,
    );
    final removed = app.meal.components[3];
    hiding.armed = true;
    await _run(
      tester,
      controller.unassignPreparedMealComponent(
        mealId: app.meal.id,
        component: removed,
      ),
    );
    await _run(
      tester,
      controller.fillPreparedMealPendingIngredient(
        mealId: app.meal.id,
        ingredient: removed.openRow,
        inventoryItemIds: [removed.inventoryItemId],
      ),
    );
    await _wait(tester);

    await _expectComplete(tester, app, 'after x and fill');
  });

  testWidgets('MP3: an edit that keeps the meal complete leaves the plans', (
    tester,
  ) async {
    final app = await _pump(tester);
    final before = {for (final p in await _plans(tester)) p.id: p.updatedAt};

    await openEditor(tester);
    await openAmountField(tester, 2, name: 'Test Passata');
    await typeAmount(tester, 2, '80');
    await closeRow(tester, 2, name: 'Test Passata');
    await saveEditor(tester);
    await _wait(tester);

    expect(app.meal.pendingRecipeIngredients, isEmpty);
    expect({for (final p in await _plans(tester)) p.id: p.updatedAt}, before);
  });

  testWidgets('MP3: a plan deleted or changed while the refresh runs stays', (
    tester,
  ) async {
    final app = await _pump(tester, slowFirstRead: true);
    final slow = _plansRepo as _SlowFirstRead;
    final controller = app.container.read(
      preparedMealsControllerProvider.notifier,
    );
    slow
      ..reads = 0
      ..hold = Completer<void>();
    final removed = app.meal.components[3];
    var done = false;
    final change = controller
        .unassignPreparedMealComponent(mealId: app.meal.id, component: removed)
        .whenComplete(() => done = true);
    for (var i = 0; i < 100 && slow.reads == 0; i++) {
      await _real(tester, () async {});
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(slow.reads, greaterThan(0));
    final plans = await _plans(tester);
    // plan-0 is accepted (gone), plan-1 is changed by someone else.
    final changed = plans.firstWhere((p) => p.id == 'plan-1');
    await _real(tester, () async {
      await _plansRepo.deletePlannedEntry('plan-0');
      await _plansRepo.savePlannedEntry(changed.copyWith(name: 'Anders'));
    });
    slow.hold!.complete();
    for (var i = 0; i < 100 && !done; i++) {
      await _real(tester, () async {});
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(await change, isTrue);
    await _wait(tester);

    final after = await _plans(tester);
    expect(after.map((p) => p.id), ['plan-1']);
    expect(after.single.name, 'Anders');
  });

  testWidgets('MP3: a plan deleted right before the write stays deleted', (
    tester,
  ) async {
    final app = await _pump(tester, deletesBeforeWrite: true);
    (_plansRepo as _DeletesBeforeWrite).doomed = 'plan-0';

    await _xOnEatPage(tester, app, 3);
    await _wait(tester);

    final after = await _plans(tester);
    expect(after.map((p) => p.id), ['plan-1']);
    expect(after.single.nutritionPending, isTrue);
  });
}

/// Runs [future] to its end while the app and the fake Firestore work.
Future<void> _run(WidgetTester tester, Future<bool> future) async {
  var done = false;
  final tracked = future.whenComplete(() => done = true);
  for (var i = 0; i < 100 && !done; i++) {
    await _real(tester, () async {});
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(await tracked, isTrue);
}
