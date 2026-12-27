// B32: the page starts with "Zuletzt gekocht"; the choice is kept. B33: the
// row scrolls sideways on its own.
//
// Red for the right reason today: the page has no switch buttons and no row
// of cards.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

DateTime _at(int day) => DateTime.utc(2026, 12, day, 12);

Future<CookbookAcceptance> _open(
  WidgetTester tester, {
  int cooked = 3,
  bool favourite = true,
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      for (var i = 1; i <= cooked; i++)
        listRecipe('r$i', 'Rezept $i', kcal: 300, pinned: favourite && i == 1),
      listVorlage('por', 'Porridge'),
    ],
  );
  app.listOptions();
  await app.seedLastCooks(tester, [
    for (var i = 1; i <= cooked; i++)
      lastCookOf('r$i', cookedAt: _at(i), cookingId: 'c$i', kcal: 300),
  ]);
  return app;
}

Finder get _page => find
    .byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical)
    .first;

void main() {
  group('B32 the choice', () {
    testWidgets('B32: the first time "Zuletzt gekocht" is chosen', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      await app.start(tester);

      expect(app.isChosen(tester, CardRow.recent), isTrue);
      handle.dispose();
    });

    testWidgets('B32: "Vorlagen" chosen, another tab, and back: still '
        '"Vorlagen"', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.templates);

      app.router.go(AppRoutes.homeDiary);
      await app.settle(tester);
      app.router.go(AppRoutes.homeInventoryTemplates);
      await app.settle(tester);

      expect(app.isChosen(tester, CardRow.templates), isTrue);
      expect(find.byKey(ListKeys.newTemplate), findsOneWidget);
      handle.dispose();
    });

    testWidgets('B32: "Favoriten" chosen, app closed and opened again: '
        'still "Favoriten"; my partner has their own choice', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.favourites);

      await app.start(tester);
      expect(app.isChosen(tester, CardRow.favourites), isTrue);

      await app.startOnPhone(tester, MemoryAppPreferences());
      expect(app.isChosen(tester, CardRow.recent), isTrue);
      expect(app.isChosen(tester, CardRow.favourites), isFalse);
      handle.dispose();
    });

    testWidgets('B32: "Favoriten" chosen and no favourite left: it stays, '
        'with its empty line', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.favourites);

      await app.tapRowHeart(tester, 'r1');

      expect(app.isChosen(tester, CardRow.favourites), isTrue);
      expect(find.byKey(ListKeys.emptyLine), findsOneWidget);
      handle.dispose();
    });
  });

  group('B33 the row scrolls sideways on its own', () {
    testWidgets('B33: a swipe moves the cards, not the page; past the last '
        'card the row stops; no other button becomes chosen', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester, cooked: 8);
      await app.start(tester);
      final pageBefore = tester.state<ScrollableState>(_page).position.pixels;
      final firstLeft = tester.getTopLeft(find.byKey(ListKeys.card('r8'))).dx;

      await tester.drag(find.byKey(ListKeys.cards), const Offset(-400, 0));
      await app.settle(tester);

      expect(
        tester.getTopLeft(find.byKey(ListKeys.card('r8'))).dx,
        lessThan(firstLeft),
        reason: 'the cards moved sideways',
      );
      expect(tester.state<ScrollableState>(_page).position.pixels, pageBefore);

      await tester.fling(
        find.byKey(ListKeys.cards),
        const Offset(-3000, 0),
        3000,
      );
      await app.settle(tester);
      final last = tester.getRect(find.byKey(ListKeys.card('r1')));
      await tester.fling(
        find.byKey(ListKeys.cards),
        const Offset(-3000, 0),
        3000,
      );
      await app.settle(tester);

      expect(tester.getRect(find.byKey(ListKeys.card('r1'))), last);
      expect(app.isChosen(tester, CardRow.recent), isTrue);
      expect(app.isChosen(tester, CardRow.favourites), isFalse);
      expect(app.isChosen(tester, CardRow.templates), isFalse);
      handle.dispose();
    });

    testWidgets('B33: switching away and back shows the start of the row', (
      tester,
    ) async {
      final app = await _open(tester, cooked: 8);
      await app.start(tester);
      final start = tester.getTopLeft(find.byKey(ListKeys.card('r8'))).dx;
      await tester.drag(find.byKey(ListKeys.cards), const Offset(-600, 0));
      await app.settle(tester);

      await app.chooseRow(tester, CardRow.favourites);
      await app.chooseRow(tester, CardRow.recent);

      expect(tester.getTopLeft(find.byKey(ListKeys.card('r8'))).dx, start);
      expect(
        start,
        tester.getTopLeft(find.text('Alle Rezepte')).dx,
        reason: 'the first card at the left margin',
      );
    });

    testWidgets('B33: a finger on the row that moves up or down scrolls the '
        'page as usual', (tester) async {
      final app = await _open(tester, cooked: 8);
      await app.start(tester);
      tester.view.physicalSize = const Size(900, 700);
      await tester.pump();
      final before = tester.state<ScrollableState>(_page).position.pixels;

      await tester.drag(find.byKey(ListKeys.cards), const Offset(0, -250));
      await app.settle(tester);

      expect(
        tester.state<ScrollableState>(_page).position.pixels,
        greaterThan(before),
      );
    });
  });
}
