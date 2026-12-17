import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_quick_entry_controller.dart';

import '../../../calories/support/fake_calories_repositories.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';
import '../../support/diary_quick_entry_test_support.dart';

final _loggedAt = DateTime(2026, 9, 26, 8, 15);

void main() {
  late FakeCalorieLogRepository calorieLog;
  late ProviderContainer container;
  final provider = diaryQuickEntryControllerProvider(
    initialLoggedAt: _loggedAt,
    initialMealType: MealType.lunch,
  );

  setUp(() {
    calorieLog = FakeCalorieLogRepository();
    container = ProviderContainer(
      overrides: quickEntryOverrides(
        calorieLog,
        plans: FakePlannedEntryRepository(),
      ),
    )..listen(provider, (_, _) {}, fireImmediately: true);
  });
  tearDown(() async {
    container.dispose();
    await calorieLog.dispose();
  });

  DiaryQuickEntryController controller() => container.read(provider.notifier);

  test('hasChanges is false as the page opened', () {
    expect(controller().hasChanges(), isFalse);
  });

  test('a typed name is a change, spaces alone are not', () {
    controller().setName('   ');
    expect(controller().hasChanges(), isFalse);

    controller().setName('Pasta');
    expect(controller().hasChanges(), isTrue);

    controller().setName('');
    expect(controller().hasChanges(), isFalse);
  });

  for (final value in DiaryQuickEntryValue.values) {
    test('a typed ${value.name} is a change, spaces alone are not', () {
      controller().setValueText(value, ' ');
      expect(controller().hasChanges(), isFalse);

      controller().setValueText(value, '12');
      expect(controller().hasChanges(), isTrue);

      controller().setValueText(value, '');
      expect(controller().hasChanges(), isFalse);
    });
  }

  test('another meal is a change, and the first meal again is not', () {
    controller().setMealType(MealType.dinner);
    expect(controller().hasChanges(), isTrue);

    controller().setMealType(MealType.lunch);
    expect(controller().hasChanges(), isFalse);
  });

  test('another day is a change, the same day at another time is not', () {
    controller().setLoggedDay(DateTime(2026, 9, 25, 8, 15));
    expect(controller().hasChanges(), isTrue);

    controller().setLoggedDay(DateTime(2026, 9, 26, 20));
    expect(controller().hasChanges(), isFalse);
  });
}
