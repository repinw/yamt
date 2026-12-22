import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

const _banane = ItemIcon(name: 'banane', generation: 1);
const _butter = ItemIcon(name: 'butter', generation: 1);
const _none = ItemIcon(name: null, generation: 1);

DiaryMealEntry _entry({
  String name = 'Banane',
  ItemIcon? icon,
  List<CalorieEntryBundleComponent>? foods,
}) => DiaryMealEntry(
  id: 'e',
  mealType: MealType.lunch,
  name: name,
  totalKcal: 90,
  totalProtein: 1,
  totalCarbs: 20,
  totalFat: 0,
  icon: icon,
  combinedFoods: foods,
);

CalorieEntryBundleComponent _food(String name, {ItemIcon? icon}) =>
    CalorieEntryBundleComponent(
      name: name,
      amountLabel: '1',
      totalKcal: 10,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
    ).withIcon(icon);

KnownItemIcons _known(Map<String, ItemIcon> byName) => KnownItemIcons(
  answers: {
    for (final e in byName.entries) KnownItemIcons.keyOf(e.key): e.value,
  },
  generation: 1,
);

void main() {
  group('DiaryMealEntry.withKnownIcons', () {
    test('a stored icon wins over a same-named one', () {
      final entry = _entry(icon: _banane);

      final shown = entry.withKnownIcons(_known({'Banane': _butter}));

      expect(shown.icon, _banane);
    });

    test('an entry without an icon takes the same-named one', () {
      final shown = _entry().withKnownIcons(_known({' banane ': _butter}));

      expect(shown.icon, _butter);
    });

    test('"nothing fits" at the entry gives way to a known icon', () {
      final shown = _entry(icon: _none)
          .withKnownIcons(_known({'Banane': _butter}));

      expect(shown.icon, _butter);
    });

    test('nothing known keeps what the entry has', () {
      expect(_entry().withKnownIcons(_known({})).icon, isNull);
      expect(_entry(icon: _none).withKnownIcons(_known({})).icon, _none);
    });

    test('the foods of a combined entry follow the same rule', () {
      final shown = _entry(
        name: 'Banane, Joghurt',
        foods: [
          _food('Banane', icon: _banane),
          _food('Joghurt'),
        ],
      ).withKnownIcons(_known({'Banane': _butter, 'Joghurt': _butter}));

      expect(shown.combinedFoods![0].icon, _banane);
      expect(shown.combinedFoods![1].icon, _butter);
    });
  });
}
