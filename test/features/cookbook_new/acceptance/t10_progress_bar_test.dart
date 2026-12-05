// T10: a bar with three segments shows how far I am on the guided pages.
//
// Red for the right reason: no widget with the key 'recipe-guided-progress'
// exists yet.
//
// Keys the builder provides: the bar `ValueKey('recipe-guided-progress')`;
// each segment `ValueKey('recipe-guided-progress-<n>')`, n = 1..3; a segment
// that is filled holds a descendant `ValueKey('recipe-guided-progress-<n>-
// filled')` (only while filled).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

const _bar = ValueKey<String>('recipe-guided-progress');

Finder _segment(int n) => find.byKey(ValueKey('recipe-guided-progress-$n'));

Finder _filled(int n) =>
    find.byKey(ValueKey('recipe-guided-progress-$n-filled'));

void _expectFilled(int count, String header, WidgetTester tester) {
  expect(find.text(header), findsOneWidget);
  expect(find.byKey(_bar), findsOneWidget);
  for (var n = 1; n <= 3; n++) {
    expect(_segment(n), findsOneWidget, reason: 'segment $n exists');
    expect(
      _filled(n),
      n <= count ? findsOneWidget : findsNothing,
      reason: 'segment $n filled on a bar of $count',
    );
  }
  // The bar stands below the title.
  expect(
    tester.getTopLeft(find.byKey(_bar)).dy,
    greaterThanOrEqualTo(tester.getBottomLeft(find.text(header)).dy),
  );
}

void main() {
  Future<CookbookAcceptance> onPage1(WidgetTester tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.startTyping(tester);
    return app;
  }

  testWidgets('T10: page 1 fills 1 of 3 segments', (tester) async {
    await onPage1(tester);

    _expectFilled(1, 'Neues Rezept · 1 von 3', tester);
  });

  testWidgets('T10: page 2 fills 2 of 3 segments', (tester) async {
    final app = await onPage1(tester);
    await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
    await app.tapText(tester, 'Weiter zu den Zutaten');

    _expectFilled(2, 'Nudelsalat · 2 von 3', tester);
  });

  testWidgets('T10: page 3 fills 3 of 3 segments', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.typeNameAndLines(tester);
    await app.tapText(tester, 'Weiter zur Zubereitung');

    _expectFilled(3, 'Nudelsalat · 3 von 3 · freiwillig', tester);
  });

  testWidgets('T10: "Zurück" from page 3 shows 2 of 3 again', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.typeNameAndLines(tester);
    await app.tapText(tester, 'Weiter zur Zubereitung');
    await app.tapLabel(tester, 'Zurück');

    _expectFilled(2, 'Nudelsalat · 2 von 3', tester);
  });

  testWidgets('T10: tapping the bar does nothing', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.typeNameAndLines(tester);
    await app.tapText(tester, 'Weiter zur Zubereitung');
    expect(find.byKey(_bar), findsOneWidget);

    for (var n = 1; n <= 3; n++) {
      await tester.tap(_segment(n), warnIfMissed: false);
      await app.settle(tester);
    }
    await tester.tap(find.byKey(_bar), warnIfMissed: false);
    await app.settle(tester);

    _expectFilled(3, 'Nudelsalat · 3 von 3 · freiwillig', tester);
  });

  testWidgets('T10: the bar has no own screen-reader label', (tester) async {
    final app = await onPage1(tester);
    expect(find.byKey(_bar), findsOneWidget);

    final labelled = find.descendant(
      of: find.byKey(_bar),
      matching: find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.label?.isNotEmpty ?? false),
      ),
    );
    expect(labelled, findsNothing);
    expect(
      find.ancestor(
        of: find.byKey(_bar),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              (w.properties.label?.contains('von 3') ?? false) &&
              w.container,
        ),
      ),
      findsNothing,
    );
    expect(app.container, isNotNull);
  });

  testWidgets('T10: the edit page shows no bar', (tester) async {
    final app = await CookbookAcceptance.open(recipes: [savedRecipe()]);
    await app.start(tester);
    await openEditPage(tester, app, 'recipe-1');

    expect(find.text('Wie heißt dein Gericht?'), findsOneWidget);
    expect(find.byKey(_bar), findsNothing);
  });
}
