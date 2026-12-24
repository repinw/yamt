import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';
import 'eat_list_fixtures.dart';

// Source: K135 in lib/features/inventory/CRITERIA.md (#1062), the table
// "Which amounts the rows show" (session decision 2026-12-24): the Vorrat
// page of a cooked meal lists the whole meal (Kidneybohnen 240 g); a combined
// meal opened only to eat lists what I eat now and follows my typing (80 g
// for a third); the diary entry page lists the amounts of the entry, as
// saved.

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K135: the Vorrat page of a cooked meal lists the whole meal, '
      'also when a portion is gone: Kidneybohnen 240 g', (tester) async {
    phone(tester);
    mockImageCache(tester);
    await openMealPage(tester, chiliOf(portions: 2));
    expect(textOf(tester, eatIngredientAmountKey('bohnen')), '240 g');
    expect(textOf(tester, eatIngredientAmountKey('zwiebel')), '90 g');
    await dockEnterNumber(tester, '1');
    expect(
      textOf(tester, eatIngredientAmountKey('bohnen')),
      '240 g',
      reason: 'my typing does not change the whole meal',
    );
  });

  testWidgets('K135: a combined meal opened only to eat lists what I eat '
      'now and follows my typing: a third is 80 g, 2 thirds 160 g, 3 thirds '
      '240 g', (tester) async {
    phone(tester);
    mockImageCache(tester);
    await openMealOnlyToEat(tester, chiliOf());
    expect(textOf(tester, eatIngredientAmountKey('bohnen')), '80 g');
    expect(textOf(tester, eatIngredientAmountKey('zwiebel')), '30 g');
    await dockEnterNumber(tester, '2');
    expect(textOf(tester, eatIngredientAmountKey('bohnen')), '160 g');
    await dockEnterNumber(tester, '3');
    expect(textOf(tester, eatIngredientAmountKey('bohnen')), '240 g');
  });

  testWidgets('K135: the diary entry page of 1 of 3 portions lists the '
      'amounts of the entry, as saved: Kidneybohnen 80 g, not the whole '
      'meal', (tester) async {
    phone(tester);
    mockImageCache(tester);
    final at = DateTime(2026, 12, 12, 12);
    final whole = chiliEntry(at: at);
    final entry = whole.copyWith(
      bundleComponents: [
        for (final (index, part) in whole.bundleComponents.indexed)
          CalorieEntryBundleComponent(
            name: part.name,
            amountLabel: '${allFoods[index].grams ~/ 3} g',
            totalKcal: part.totalKcal / 3,
            totalProtein: part.totalProtein / 3,
            totalCarbs: part.totalCarbs / 3,
            totalFat: part.totalFat / 3,
            imageUrl: part.imageUrl,
            icon: part.icon,
            sourceInventoryItemId: part.sourceInventoryItemId,
          ),
      ],
    );
    await openEntry(tester, entry, meals: [chiliOf()]);
    expect(textOf(tester, eatIngredientAmountKey('bohnen')), '80 g');
    expect(textOf(tester, eatIngredientAmountKey('zwiebel')), '30 g');
  });
}
