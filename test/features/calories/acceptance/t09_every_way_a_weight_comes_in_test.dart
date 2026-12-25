import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/application/calorie_goal_seed_weight_flow.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/health/application/manual_health_weight_entries_controller.dart';
import 'package:yamt/features/health/domain/health_weight_sample.dart';

import 'acceptance_harness.dart';

// The base person of T7: weighed through day 30, then not; eats 2050 through
// day 30 and 1500 from day 31. Today is day 70. Every row writes the weight
// the way the app does (the real controller and flow over fake repositories),
// then a fresh container computes the Verbrauch through dailyTdeeProvider.
//
// Driven without a widget: "entered in the diary" and "added as a weighing in
// Fortschritt" both end in ManualHealthWeightEntriesController.saveEntry (the
// diary dialog and the Fortschritt weighing share it), so both rows call it;
// the start weight with a new goal runs seedCalculatorWeightIfMissing, the
// flow that the goal save calls.

Person basePerson() =>
    Person(eats: (day) => day <= 30 ? 2050 : 1500, weighs: (day) => day <= 30);

ProviderRig rigOf(Person person, {List<HealthWeightSample> cloud = const []}) {
  final rig = ProviderRig(
    person: person,
    settings: planSettings(),
    todayDay: 70,
    cloudSamples: cloud,
  );
  addTearDown(rig.dispose);
  return rig;
}

Future<Verbrauch> verbrauchThroughApp(ProviderRig rig) {
  return rig.use((container) async {
    container.listen(dailyTdeeProvider, (_, _) {});
    final tdee = await container.read(dailyTdeeProvider.future);
    return Verbrauch(tdee.byDay);
  });
}

void expectCountsOnDay50(Verbrauch verbrauch) {
  expectEqualDays(verbrauch, 44, 43);
  expectDifferentDays(verbrauch, 50, 49);
}

final FutureProviderFamily<void, double> _seedProvider =
    FutureProvider.family<void, double>((ref, weightKg) {
      return seedCalculatorWeightIfMissing(
        ref: ref,
        day: dayOf(50),
        weightKg: weightKg,
        onSeedSaved: (_) async => true,
      );
    });

void main() {
  group('T9: every way a weight comes in counts the same', () {
    test('T9: entered in the diary counts', () async {
      final person = basePerson();
      final rig = rigOf(person);
      await rig.use((container) async {
        final controller = container.read(
          manualHealthWeightEntriesControllerProvider.notifier,
        );
        await container.read(
          manualHealthWeightEntriesControllerProvider.future,
        );
        expect(
          await controller.saveEntry(
            day: dayOf(50),
            weightKg: person.weightOn(50),
          ),
          isTrue,
        );
      });
      expectCountsOnDay50(await verbrauchThroughApp(rig));
    });

    test('T9: added as a weighing in Fortschritt counts', () async {
      final person = basePerson();
      final rig = rigOf(person);
      await rig.use((container) async {
        await container.read(
          manualHealthWeightEntriesControllerProvider.future,
        );
        await container
            .read(manualHealthWeightEntriesControllerProvider.notifier)
            .saveEntry(day: dayOf(50), weightKg: person.weightOn(50));
      });
      expectCountsOnDay50(await verbrauchThroughApp(rig));
    });

    test('T9: a weight from Health counts', () async {
      final person = basePerson();
      final rig = rigOf(
        person,
        cloud: [
          HealthWeightSample(
            recordedAt: DateTime(2026, 2, 23, 8),
            weightKg: person.weightOn(50),
            sourcePackageName: 'com.scale',
          ),
        ],
      );
      expect(dayOf(50), DateTime(2026, 2, 23));
      expectCountsOnDay50(await verbrauchThroughApp(rig));
    });

    test(
      'T9: a weight from Health that is ignored in Fortschritt does not count',
      () async {
        final person = basePerson();
        final sample = HealthWeightSample(
          recordedAt: DateTime(2026, 2, 23, 8),
          weightKg: person.weightOn(50),
          sourcePackageName: 'com.scale',
        );
        final rig = rigOf(person, cloud: [sample]);
        await rig.use((container) async {
          await container.read(
            manualHealthWeightEntriesControllerProvider.future,
          );
          expect(
            await container
                .read(manualHealthWeightEntriesControllerProvider.notifier)
                .setIgnored(sample, ignored: true),
            isTrue,
          );
        });
        final verbrauch = await verbrauchThroughApp(rig);
        expectEqualDays(verbrauch, 44, 43);
        expectEqualDays(verbrauch, 50, 49);
      },
    );

    test(
      'T9: the start weight saved with a new goal on day 50 counts',
      () async {
        final person = basePerson();
        final rig = rigOf(person);
        await rig.use((container) async {
          await container.read(
            manualHealthWeightEntriesControllerProvider.future,
          );
          await container.read(_seedProvider(person.weightOn(50)).future);
        });
        expect(
          rig.manual.entries.where((entry) => entry.day == dayOf(50)),
          hasLength(1),
          reason: 'the start weight flow saved no weight',
        );
        expectCountsOnDay50(await verbrauchThroughApp(rig));
      },
    );

    test(
      'T9: a weighing of day 50 that is deleted later is as if never weighed',
      () async {
        final person = basePerson();
        final rig = rigOf(person);
        await rig.use((container) async {
          await container.read(
            manualHealthWeightEntriesControllerProvider.future,
          );
          final controller = container.read(
            manualHealthWeightEntriesControllerProvider.notifier,
          );
          await controller.saveEntry(
            day: dayOf(50),
            weightKg: person.weightOn(50),
          );
          final saved = rig.manual.entries.singleWhere(
            (entry) => entry.day == dayOf(50),
          );
          expect(await controller.deleteEntry(saved), isTrue);
        });
        final verbrauch = await verbrauchThroughApp(rig);
        expectEqualDays(verbrauch, 44, 43);
        expectEqualDays(verbrauch, 50, 49);
      },
    );

    test('T9: the weighing of day 30 edited uses the new value', () async {
      final person = basePerson();
      final untouched = await verbrauchThroughApp(rigOf(person));
      final rig = rigOf(person);
      await rig.use((container) async {
        await container.read(
          manualHealthWeightEntriesControllerProvider.future,
        );
        final entry = rig.manual.entries.singleWhere((e) => e.id == 'w30');
        await container
            .read(manualHealthWeightEntriesControllerProvider.notifier)
            .updateEntry(
              entry,
              recordedAt: entry.recordedAt!,
              weightKg: entry.weightKg + 3,
            );
      });
      final edited = await verbrauchThroughApp(rig);
      expect(
        (edited[43] - untouched[43]).abs(),
        greaterThan(1e-6),
        reason: 'the edited value of day 30 changes nothing',
      );
      // The hold still starts on day 44.
      expectDifferentDays(edited, 43, 42);
      expectEqualDays(edited, 44, 43);
      expectEqualDays(edited, 60, 43);
    });
  });
}
