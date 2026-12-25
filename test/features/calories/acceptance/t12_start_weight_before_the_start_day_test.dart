import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/application/calorie_goal_seed_weight_flow.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/health/application/manual_health_weight_entries_controller.dart';

import 'acceptance_harness.dart';

// Given: no weight on day 1, and the person eats 1500 every day.
final FutureProviderFamily<void, double> _seedOnDay0 =
    FutureProvider.family<void, double>((ref, weightKg) {
      return seedCalculatorWeightIfMissing(
        ref: ref,
        day: dayOf(0),
        weightKg: weightKg,
        onSeedSaved: (_) async => true,
      );
    });

void main() {
  group('T12: the start weight from the day before the start day counts', () {
    test('T12: start weight on day 0, none after: stays 2600', () {
      final person = Person(
        eats: (_) => 1500,
        firstDay: 0,
        weighs: (day) => day == 0,
      );
      expectStays(
        verbrauchOf(person, planSettings(), days: 40),
        2600,
        days: 40,
      );
    });

    test('T12: start weight on day 0, one on day 7 (series)', () {
      final person = Person(
        eats: (_) => 1500,
        firstDay: 0,
        weighs: (day) => day == 0 || day == 7,
      );
      final verbrauch = verbrauchOf(person, planSettings(), days: 40);
      for (var day = 1; day <= 6; day++) {
        expect(verbrauch[day], closeTo(2600, 1), reason: 'day $day');
      }
      expectDifferentDays(verbrauch, 7, 6);
    });

    test('T12: a weight on day -1, one on day 7: the earlier one is out', () {
      final person = Person(
        eats: (_) => 1500,
        firstDay: -1,
        weighs: (day) => day == -1 || day == 7,
      );
      expectStays(
        verbrauchOf(person, planSettings(), days: 40),
        2600,
        days: 40,
      );
    });

    test('T12: goal saved in the middle of day 0, start weight saved on day 0, '
        'one on day 7', () async {
      final person = Person(
        eats: (_) => 1500,
        firstDay: 0,
        weighs: (day) => day == 7,
      );
      final settings = planSettings(savedInTheMiddleOfDay0: true);
      final rig = ProviderRig(person: person, settings: settings, todayDay: 40);
      addTearDown(rig.dispose);
      await rig.use((container) async {
        await container.read(
          manualHealthWeightEntriesControllerProvider.future,
        );
        // The start weight of the goal save lands on day 0.
        await container.read(_seedOnDay0(80).future);
      });
      expect(
        rig.manual.entries.where((entry) => entry.day == dayOf(0)),
        hasLength(1),
        reason: 'the start weight flow saved no weight on day 0',
      );
      final verbrauch = await rig.use((container) async {
        container.listen(dailyTdeeProvider, (_, _) {});
        final tdee = await container.read(dailyTdeeProvider.future);
        expect(tdee.startDay, dayOf(1));
        return Verbrauch(tdee.byDay);
      });
      for (var day = 1; day <= 6; day++) {
        expect(verbrauch[day], closeTo(2600, 1), reason: 'day $day');
      }
      expectDifferentDays(verbrauch, 7, 6);
    });
  });
}
