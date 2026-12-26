// R3: kcal and macros stand in one strip under the photo (changed 2026-12-25),
// with the note under it, above the row of the version button; F7: every
// Fassung shows its own values; F17: the texts in the
// place of values that could not be estimated.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';

import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'recipe_page_harness.dart';

void main() {
  final values = find.byKey(key('recipe-values'));
  final note = find.byKey(key('recipe-values-note'));

  testWidgets('R3: never cooked: estimate with "≈", F, KH, E in this order, '
      'and its note', (tester) async {
    await openRecipePage(tester);

    expect(textOf(values), '≈ 400 kcal F 10 g KH 20 g E 40 g');
    expect(textOf(note), 'pro Portion · geschätzt, noch nie gekocht');
    expect(topOf(tester, note), greaterThan(topOf(tester, values)));
    expect(
      topOf(tester, values),
      lessThan(topOf(tester, find.byKey(key('recipe-version')))),
    );
    expect(
      topOf(tester, note),
      lessThan(topOf(tester, find.byKey(key('recipe-version')))),
    );
    // The hero shows no kcal any more.
    expect(find.textContaining('kcal pro Portion'), findsNothing);
  });

  testWidgets('R3: the macro numbers carry the fixed colours, the labels not', (
    tester,
  ) async {
    await openRecipePage(tester);
    final colors = MacroGrams.textColors(
      tester.element(values),
      palette: FoodLabelColors.of(tester.element(values)),
    );

    Color? colorOf(String number, [String? label]) {
      for (final element
          in find
              .descendant(of: values, matching: find.byType(RichText))
              .evaluate()) {
        Color? found;
        void visit(InlineSpan span, TextStyle? inherited) {
          if (span is! TextSpan) return;
          final style = inherited?.merge(span.style) ?? span.style;
          final read = plain(span.text ?? '').trim();
          if (read == (label ?? number)) found = style?.color;
          for (final child in span.children ?? const <InlineSpan>[]) {
            visit(child, style);
          }
        }

        visit((element.widget as RichText).text, null);
        if (found != null) return found;
      }
      return null;
    }

    expect(colorOf('10 g'), colors.fat);
    expect(colorOf('20 g'), colors.carbs);
    expect(colorOf('40 g'), colors.protein);
    final macro = [colors.fat, colors.carbs, colors.protein];
    for (final label in ['F', 'KH', 'E']) {
      expect(macro, isNot(contains(colorOf(label))), reason: 'Label $label.');
    }
  });

  testWidgets('F7: a Fassung shows its own estimate, not the Original’s', (
    tester,
  ) async {
    await openRecipePage(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );

    expect(textOf(values), '≈ 200 kcal F 5 g KH 10 g E 20 g');
    expect(textOf(note), 'pro Portion · geschätzt, noch nie gekocht');
  });

  testWidgets(
    'R3: a cooking with 2 lines open: "≈" and the count in the note',
    (tester) async {
      // Lines 0 and 1 open: (800 + 480) kcal / 4 portions.
      final run = runOf(
        originalLines,
        settle: {for (var i = 2; i < 5; i++) i: const LineIgnored()},
      );
      await openRecipePage(tester, runs: [run]);

      expect(textOf(values), '≈ 320 kcal F 8 g KH 16 g E 32 g');
      expect(textOf(note), 'pro Portion · dieses Kochen, noch 2 offen');
    },
  );

  testWidgets('R3: a cooking with no line open: real values, no "≈"', (
    tester,
  ) async {
    // 1000 g of an item with 160 kcal, 16 g E, 8 g KH, 4 g F per 100 g,
    // for 4 portions.
    final item = vorratItem('i-1', kcal: 160, protein: 16, carbs: 8, fat: 4);
    final run = runOf(
      originalLines,
      settle: {
        0: takes('i-1', 1000),
        for (var i = 1; i < 5; i++) i: const LineIgnored(),
      },
    );
    await openRecipePage(tester, runs: [run], items: [item]);

    expect(textOf(values), '400 kcal F 10 g KH 20 g E 40 g');
    expect(textOf(note), 'pro Portion · dieses Kochen');
  });

  group('F17: values that could not be estimated', () {
    testWidgets('while the estimate runs: the waiting line, no number', (
      tester,
    ) async {
      final app = await openHousehold(
        tester,
        recipes: [pageOriginal(hasEstimate: false)],
      );
      app.estimates.hold();
      await showPage(tester, app);

      expect(txt('Nährwerte werden geschätzt …'), findsOneWidget);
      expect(values, findsNothing);
      expect(txtHas('0 kcal'), findsNothing);
      app.estimates.release();
      await settlePage(tester);
    });

    testWidgets('after a failed call: "Wir konnten die Nährwerte noch nicht '
        'schätzen."', (tester) async {
      final app = await openHousehold(
        tester,
        recipes: [pageOriginal(hasEstimate: false)],
      );
      app.estimates.failure = Exception('offline');
      await showPage(tester, app);

      expect(
        txt('Wir konnten die Nährwerte noch nicht schätzen.'),
        findsOneWidget,
      );
      expect(txt('Nährwerte werden geschätzt …'), findsNothing);
      expect(values, findsNothing);
      expect(txtHas('0 kcal'), findsNothing);
    });

    testWidgets('the app tries once per start: reopening the page after a '
        'failure asks nothing again', (tester) async {
      final app = await openHousehold(
        tester,
        recipes: [pageOriginal(hasEstimate: false)],
      );
      app.estimates.failure = Exception('offline');
      final page = await showPage(tester, app);
      expect(app.estimates.calls, 1);

      await reopen(tester, page);

      expect(app.estimates.calls, 1, reason: 'One try per start of the app.');
      expect(
        txt('Wir konnten die Nährwerte noch nicht schätzen.'),
        findsOneWidget,
      );
    });

    testWidgets('a new start of the app tries again, and the values replace '
        'the notice', (tester) async {
      final first = await openHousehold(
        tester,
        recipes: [pageOriginal(hasEstimate: false)],
      );
      first.estimates.failure = Exception('offline');
      await showPage(tester, first);
      expect(
        txt('Wir konnten die Nährwerte noch nicht schätzen.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());

      // The next start: a new container over the same household, online now.
      final second = await tester.runAsync(
        () => ShownApp.open(
          recipes: [pageOriginal(hasEstimate: false)],
          store: first.store,
          extraOverrides: [
            appVersionProvider.overrideWith((ref) async => '3.12.0+1'),
            shoppingListRepositoryProvider.overrideWithValue(
              FakeShoppingListRepository(),
            ),
          ],
        ),
      );
      await showPage(tester, second!);

      expect(second.estimates.calls, 1);
      expect(textOf(values), startsWith('≈ 999 kcal'));
      expect(
        txt('Wir konnten die Nährwerte noch nicht schätzen.'),
        findsNothing,
      );
    });

    testWidgets('a Fassung is tried once per start too, and again at a new '
        'start', (tester) async {
      final first = await openHousehold(
        tester,
        versions: [haehnchen(estimated: false)],
      );
      first.estimates.failure = Exception('offline');
      final page = await showPage(tester, first, choose: 'v-haehnchen');
      expect(first.estimates.calls, 1);
      await reopen(tester, page);
      expect(first.estimates.calls, 1, reason: 'One try per start.');
      await tester.pumpWidget(const SizedBox());

      final second = await tester.runAsync(
        () => ShownApp.open(
          recipes: [pageOriginal()],
          versions: [haehnchen(estimated: false)],
          store: first.store,
          extraOverrides: [
            appVersionProvider.overrideWith((ref) async => '3.12.0+1'),
            shoppingListRepositoryProvider.overrideWithValue(
              FakeShoppingListRepository(),
            ),
          ],
        ),
      );
      await showPage(tester, second!, choose: 'v-haehnchen');

      expect(second.estimates.calls, 1);
      expect(textOf(values), startsWith('≈ 999 kcal'));
    });

    testWidgets('a Fassung without an estimate shows no values of the '
        'Original', (tester) async {
      final app = await openHousehold(
        tester,
        versions: [haehnchen(estimated: false)],
      );
      app.estimates.failure = Exception('offline');
      await showPage(tester, app, choose: 'v-haehnchen');

      expect(textOf(values), isNot(contains('400 kcal')));
      expect(
        txt('Wir konnten die Nährwerte noch nicht schätzen.'),
        findsOneWidget,
      );
    });
  });
}
