// SB4 of lib/core/widgets/CRITERIA.md (#1021): a logged food is named with
// its amount.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/combined_calorie_entry.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/logged_entry_snack_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

final _now = DateTime(2026, 12, 28, 12);

CalorieEntry _food(String name, double amount, ConsumedUnit unit) =>
    CalorieEntry.create(
      id: name,
      userId: 'u',
      name: name,
      mealType: MealType.lunch,
      consumedAmount: amount,
      consumedUnit: unit,
      per100Kcal: 90,
      per100Protein: 1,
      per100Carbs: 20,
      per100Fat: 0,
      loggedAt: _now,
    );

CalorieEntryBundleComponent _component(String name, double kcal) =>
    CalorieEntryBundleComponent(
      name: name,
      amountLabel: '100 g',
      totalKcal: kcal,
      totalProtein: 1,
      totalCarbs: 1,
      totalFat: 1,
    );

final _curry = CalorieEntry.bundle(
  id: 'curry',
  userId: 'u',
  name: 'Curry',
  mealType: MealType.lunch,
  totalKcal: 500,
  totalProtein: 20,
  totalCarbs: 50,
  totalFat: 10,
  bundleSourcePreparedMealId: 'meal',
  bundleConsumedPortions: 1,
  bundleTotalPortions: 4,
  bundleComponents: [_component('Reis', 500)],
);

final CalorieEntry _cake = buildQuickCalorieEntry(
  id: 'cake',
  userId: 'u',
  name: 'Kuchen',
  mealType: MealType.snack,
  loggedAt: _now,
  now: _now,
  kcal: 350,
);

final CalorieEntry _combined = buildCombinedCalorieEntry(
  id: 'combined',
  userId: 'u',
  mealType: MealType.lunch,
  loggedAt: _now,
  now: _now,
  components: [_component('Brot', 400), _component('Käse', 240)],
);

Future<void> _show(
  WidgetTester tester,
  CalorieEntry entry, {
  String? message,
  Locale locale = const Locale('de'),
  Future<bool> Function()? onUndo,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: const Scaffold(),
      ),
    ),
  );
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).showLoggedEntry(
    entry,
    message: message,
    onUndo: onUndo ?? () async => true,
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (entry, first, second) in [
    (
      _food('Banane', 120, ConsumedUnit.grams),
      'Banane eingetragen',
      '120 g · gerade eben',
    ),
    (
      _food('Milch', 250, ConsumedUnit.milliliters),
      'Milch eingetragen',
      '250 ml · gerade eben',
    ),
    (_curry, 'Curry eingetragen', '1 von 4 Portionen · gerade eben'),
    (_cake, 'Kuchen eingetragen', '350 kcal · gerade eben'),
    (_combined, '${_combined.name} eingetragen', '640 kcal · gerade eben'),
  ]) {
    testWidgets('SB4: "$first" with "$second" and the picture', (tester) async {
      await _show(tester, entry);

      expect(find.text(first), findsOneWidget);
      expect(find.text(second), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppSnackBarCard),
          matching: find.byType(AppItemPicture),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('SB4: a plan that is no longer in the Vorrat keeps its text and '
      'gets its amount', (tester) async {
    await _show(
      tester,
      _food('Skyr', 200, ConsumedUnit.grams),
      message: 'Eingetragen – nicht mehr im Vorrat',
    );

    expect(find.text('Eingetragen – nicht mehr im Vorrat'), findsOneWidget);
    expect(find.text('200 g · gerade eben'), findsOneWidget);
  });

  testWidgets('SB4: in English', (tester) async {
    await _show(
      tester,
      _food('Banane', 120, ConsumedUnit.grams),
      locale: const Locale('en'),
    );

    expect(find.text('Banane logged'), findsOneWidget);
    expect(find.text('120 g · just now'), findsOneWidget);
  });

  testWidgets('SB4: "Rückgängig" undoes the entry', (tester) async {
    var undone = false;
    await _show(
      tester,
      _food('Banane', 120, ConsumedUnit.grams),
      onUndo: () async => undone = true,
    );
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();

    expect(undone, isTrue);
  });
}
