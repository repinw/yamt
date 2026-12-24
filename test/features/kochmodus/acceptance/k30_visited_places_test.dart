import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

// K30 (changed 2026-12-24): a place I have visited in this cooking looks
// filled; a place I have not visited yet looks different. The tests say
// which places look alike, never which color they have.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The fill of the place [label] of the bar.
  Color? fillOf(WidgetTester tester, String label) => tester
      .widget<Material>(
        find.ancestor(of: place(label), matching: find.byType(Material)).first,
      )
      .color;

  const stepsAfter = ['4', '5', '6', '7', 'Portionen'];

  void expectVisited(
    WidgetTester tester, {
    required String here,
    required List<String> filled,
    required List<String> notVisited,
  }) {
    final current = fillOf(tester, here);
    final filledFill = filled.isEmpty ? null : fillOf(tester, filled.first);
    final plainFill = fillOf(tester, notVisited.first);
    for (final label in filled) {
      expect(fillOf(tester, label), filledFill, reason: '"$label" is filled');
    }
    for (final label in notVisited) {
      expect(
        fillOf(tester, label),
        plainFill,
        reason: '"$label" is not visited yet',
      );
    }
    expect(plainFill, isNot(current), reason: 'not visited and current');
    if (filledFill != null) {
      expect(filledFill, isNot(plainFill), reason: 'filled and not visited');
      expect(filledFill, isNot(current), reason: 'filled and current');
    }
  }

  group('K30: visited places look filled', () {
    testWidgets('K30: at Bereitlegen only: nothing is filled', (tester) async {
      await openExample(tester, harness, step: CookRunStep.pots, width: 1600);
      expect(onMise, findsOneWidget);

      expectVisited(
        tester,
        here: 'Bereitlegen',
        filled: const [],
        notVisited: ['Utensilien', ...numbered(7), 'Portionen'],
      );
    });

    testWidgets('K30: up to step 3, on step 3: Bereitlegen, Utensilien, 1 '
        'and 2 are filled', (tester) async {
      await openExample(tester, harness, at: 2, width: 1600);

      expectVisited(
        tester,
        here: '3',
        filled: const ['Bereitlegen', 'Utensilien', '1', '2'],
        notVisited: stepsAfter,
      );
    });

    testWidgets('K30: up to step 3, then "Utensilien": 1 to 3 and Bereitlegen '
        'stay filled', (tester) async {
      await openExample(tester, harness, at: 2, width: 1600);

      await tapPlace(tester, harness, 'Utensilien');

      expect(onUtensils, findsOneWidget);
      expectVisited(
        tester,
        here: 'Utensilien',
        filled: const ['Bereitlegen', '1', '2', '3'],
        notVisited: stepsAfter,
      );
    });

    testWidgets('K30: up to step 3, then "Bereitlegen": Utensilien and 1 to '
        '3 stay filled', (tester) async {
      await openExample(tester, harness, at: 2, width: 1600);

      await tapPlace(tester, harness, 'Bereitlegen');

      expect(onMise, findsOneWidget);
      expectVisited(
        tester,
        here: 'Bereitlegen',
        filled: const ['Utensilien', '1', '2', '3'],
        notVisited: stepsAfter,
      );
    });

    testWidgets('K30: up to step 5, then "Zurück" to step 2: the steps I '
        'went through stay filled', (tester) async {
      await openExample(tester, harness, at: 4, width: 1600);
      for (var i = 0; i < 3; i++) {
        await tapText(tester, harness, 'Zurück');
      }
      expect(onStep(2), findsOneWidget);

      expectVisited(
        tester,
        here: '2',
        filled: const ['Bereitlegen', 'Utensilien', '1', '3', '4', '5'],
        notVisited: const ['6', '7', 'Portionen'],
      );
    });

    testWidgets('K30: a step I jump to makes the places up to it filled, and '
        'jumping back keeps them', (tester) async {
      await openExample(tester, harness, width: 1600);

      await tapPlace(tester, harness, '3');
      await tapPlace(tester, harness, '1');

      expect(onStep(1), findsOneWidget);
      expectVisited(
        tester,
        here: '1',
        filled: const ['Bereitlegen', 'Utensilien', '2', '3'],
        notVisited: stepsAfter,
      );
    });

    testWidgets('K30: up to step 3, closed, opened again: the same places '
        'are filled', (tester) async {
      await openExample(tester, harness, at: 2, width: 1600);
      await tapPlace(tester, harness, 'Utensilien');

      await reopenExample(tester, harness, width: 1600);

      // K38: it opens on step 3.
      expect(onStep(3), findsOneWidget);
      expectVisited(
        tester,
        here: '3',
        filled: const ['Bereitlegen', 'Utensilien', '1', '2'],
        notVisited: stepsAfter,
      );
    });
  });
}
