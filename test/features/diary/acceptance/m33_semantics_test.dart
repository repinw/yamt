// M33 of lib/features/diary/CRITERIA.md (#1015 step 2): what a screen reader
// reads on the macro tiles of the meal page and in the view choice. The
// spoken words come from the platform; the tests check name, value, button
// role, selected and enabled states.
import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

void main() {
  testWidgets('M33: each macro tile reads its name and its value', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final harness = await mealDay(
      eaten: [
        food(
          'e1',
          'Putenbrust',
          MealType.lunch,
          kcal: 200,
          protein: 50,
          carbs: 40,
          fat: 10,
        ),
      ],
      view: FoodListView.bars,
    );
    await harness.pumpHome(tester);
    await tester.tap(find.byKey(MealBarKeys.heading('lunch')));
    await settle(tester);

    for (final (kind, name, value) in [
      (DiaryBudgetMacroKind.protein, 'Eiweiß', '50'),
      (DiaryBudgetMacroKind.carbs, 'Kohlenhydrate', '40'),
      (DiaryBudgetMacroKind.fat, 'Fett', '10'),
    ]) {
      final tile = find.byKey(MealPageKeys.macroTile(kind));
      final node = tester.getSemantics(tile);
      expect(node.label, contains(name), reason: 'the tile reads its name');
      expect(node.value, contains(value), reason: '$name reads its value');
      expect(node.value, contains('g'), reason: '$name reads its unit');
    }
    semantics.dispose();
  });

  testWidgets('M33: "Balken" and "Liste" read as buttons, the chosen one as '
      'selected; "Mit Bildern" and "Tabelle" as buttons that are not '
      'available', (tester) async {
    final semantics = tester.ensureSemantics();
    final harness = await mealDay(
      eaten: [food('e1', 'Putenbrust', MealType.lunch)],
      view: FoodListView.bars,
    );
    await harness.pumpHome(tester);
    await openViewChoice(tester);

    for (final view in FoodListView.values) {
      final node = tester.getSemantics(
        find.byKey(DiaryDashboardKeys.mode(view.id)),
      );
      expect(node.label, contains(view.label), reason: view.label);
      final chosen = view == FoodListView.bars;
      final available = view == FoodListView.bars || view == FoodListView.list;
      expect(
        node,
        isSemantics(
          isButton: true,
          hasSelectedState: true,
          isSelected: chosen,
          hasEnabledState: true,
          isEnabled: available,
        ),
        reason: '${view.label}: button, selected=$chosen, enabled=$available',
      );
    }
    semantics.dispose();
  });

  testWidgets('M33: each side of the switch on the meal page reads only its '
      'own word and whether it is selected', (tester) async {
    final semantics = tester.ensureSemantics();
    final harness = await mealDay(
      eaten: [food('e1', 'Putenbrust', MealType.lunch, kcal: 200)],
      planned: [food('p1', 'Skyr', MealType.lunch, kcal: 100)],
      view: FoodListView.bars,
    );
    await harness.pumpHome(
      tester,
      location: AppRoutes.homeDiaryMealPath('lunch'),
    );

    void expectOwnWordOnly() {
      final nodes = _nodesUnder(
        tester.getSemantics(find.byKey(MealPageKeys.switchControl)),
      );
      final labels = [for (final node in nodes) node.label.trim()]
        ..removeWhere((label) => label.isEmpty);
      for (final label in labels) {
        expect(
          label.contains('Gegessen') && label.contains('Mit Geplantem'),
          isFalse,
          reason: 'a side reads "$label", both words',
        );
      }
      expect(labels.where((l) => l == 'Gegessen'), hasLength(1));
      expect(labels.where((l) => l == 'Mit Geplantem'), hasLength(1));
    }

    String selectedWord() {
      final nodes = _nodesUnder(
        tester.getSemantics(find.byKey(MealPageKeys.switchControl)),
      );
      final selected = [
        for (final node in nodes)
          if (node.getSemanticsData().flagsCollection.isSelected ==
              Tristate.isTrue)
            node,
      ];
      expect(selected, hasLength(1), reason: 'one side is selected');
      return _nodesUnder(selected.single)
          .map((node) => node.label.trim())
          .firstWhere((label) => label.isNotEmpty, orElse: () => '');
    }

    expectOwnWordOnly();
    expect(selectedWord(), 'Mit Geplantem');

    await tester.tap(find.byKey(MealPageKeys.switchEaten));
    await settle(tester);

    expectOwnWordOnly();
    expect(selectedWord(), 'Gegessen');
    semantics.dispose();
  });

  for (final (empty, key, name, number) in [
    (false, MealBarKeys.heading('lunch'), 'Mittagessen', '300 / 730'),
    (true, MealBarKeys.emptyLine('breakfast'), 'Frühstück', '0 / 292'),
  ]) {
    testWidgets('M33: ${empty ? 'an empty' : 'a filled'} meal time reads '
        'its name once, as one button that opens the page, with its '
        'figures', (tester) async {
      final semantics = tester.ensureSemantics();
      final harness = await mealDay(
        eaten: [
          food(
            'e1',
            'Putenbrust',
            MealType.lunch,
            kcal: 300,
            protein: 50,
            carbs: 40,
            fat: 10,
          ),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      final node = tester.getSemantics(find.byKey(key));
      final label = node.label.replaceAll('\u00A0', ' ');
      expect(
        name.allMatches(label).length,
        1,
        reason: 'the label reads "$label"',
      );
      expect(
        node,
        isSemantics(isButton: true, hasTapAction: true),
        reason: 'one button with a tap action: "$label"',
      );
      expect(label, contains(number), reason: 'the label reads "$label"');
      if (!empty) {
        for (final value in ['50', '40', '10']) {
          expect(label, contains(value), reason: 'the label reads "$label"');
        }
      }
      semantics.dispose();
    });
  }
}

/// [node] and every semantics node below it.
List<SemanticsNode> _nodesUnder(SemanticsNode node) {
  final found = <SemanticsNode>[node];
  node.visitChildren((child) {
    found.addAll(_nodesUnder(child));
    return true;
  });
  return found;
}
