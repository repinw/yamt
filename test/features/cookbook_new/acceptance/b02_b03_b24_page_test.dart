// B2, B3, B24: the Kochbuch page: the button "Frei kochen" alone in its line,
// the header without "Neu", and the page from top to bottom. (B1 is retired.)
//
// Red for the right reason today: "Frei kochen" is a tile of the strip under
// "Ohne Rezept" with a line under it, and the switch buttons, the row of
// cards and the heading "Alle Rezepte" do not exist.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_running_section.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';

import '../../recipes/last_cook/last_cook_harness.dart' as cooks;
import 'acceptance_harness.dart';
import 'list_harness.dart';

void main() {
  testWidgets('B2: the button "Frei kochen" starts free cooking', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open();
    app.listOptions();
    await app.start(tester);
    expect(find.byType(CookbookPage), findsOneWidget);
    expect(find.byKey(ListKeys.freeCooking), findsOneWidget);
    expect(find.text('Frei kochen'), findsOneWidget);

    await tester.tap(find.byKey(ListKeys.freeCooking));
    await app.settle(tester);

    expect(find.byType(KochmodusPage), findsOneWidget);
  });

  testWidgets('B2: no line of text under "Frei kochen"; the line "Zutaten '
      'sagen oder schreiben" shows nowhere', (tester) async {
    final app = await CookbookAcceptance.open();
    app.listOptions();
    await app.start(tester);

    expect(find.text('Zutaten sagen oder schreiben'), findsNothing);
    expect(find.textContaining('Zutaten sagen'), findsNothing);
  });

  testWidgets('B3: the header has no "Neu"', (tester) async {
    final app = await CookbookAcceptance.open(recipes: [savedRecipe()]);
    app.listOptions();
    await app.start(tester);

    // The page has loaded: its title and a recipe row stand there.
    expect(find.text('Kochbuch'), findsWidgets);
    expect(find.text('Nudelsalat'), findsOneWidget);
    expect(find.text('Neu'), findsNothing);
    expect(find.byTooltip('Neu'), findsNothing);
  });

  testWidgets('B24: the page from top to bottom', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [
        listRecipe('sha', 'Shakshuka', kcal: 324),
        listVorlage('por', 'Porridge'),
      ],
    );
    app.listOptions();
    await app.seedLastCooks(tester, [
      lastCookOf(
        'sha',
        cookedAt: DateTime.utc(2026, 12, 22, 18, 40),
        kcal: 351,
      ),
    ]);
    // A run is running.
    await tester.runAsync(
      () => app.kitchen.start(
        cooks.freeRun(toCookbook: false, startedAt: DateTime.utc(2026, 12, 23)),
      ),
    );
    await app.start(tester);

    double top(Finder f, String what) {
      expect(f, findsOneWidget, reason: what);
      return tester.getTopLeft(f).dy;
    }

    final header = top(find.text('Utensilien'), 'the header (1)');
    final running = top(
      find.byKey(CookbookRunningSection.titleKey),
      '"Läuft" (2)',
    );
    final free = top(find.byKey(ListKeys.freeCooking), '"Frei kochen" (3)');
    final recent = top(
      find.byKey(ListKeys.switchButton(CardRow.recent)),
      'switch "Zuletzt gekocht" (4)',
    );
    final favourites = top(
      find.byKey(ListKeys.switchButton(CardRow.favourites)),
      'switch "Favoriten" (4)',
    );
    final templates = top(
      find.byKey(ListKeys.switchButton(CardRow.templates)),
      'switch "Vorlagen" (4)',
    );
    final cards = top(find.byKey(ListKeys.cards), 'the row of cards (5)');
    final heading = top(find.text('Alle Rezepte'), 'the heading (6)');
    final sort = top(find.byKey(ListKeys.sort), 'the sort button (6)');
    final row = top(find.byKey(ListKeys.row('sha')), 'the list (7)');

    expect(header, lessThan(running));
    expect(running, lessThan(free));
    expect(free, lessThan(recent));
    expect(recent, lessThan(cards));
    expect(cards, lessThan(heading));
    expect(heading, lessThan(row));
    expect((sort - heading).abs(), lessThan(40), reason: 'sort at the heading');
    expect(
      tester.getTopLeft(find.byKey(ListKeys.switchButton(CardRow.recent))).dx,
      lessThan(
        tester
            .getTopLeft(find.byKey(ListKeys.switchButton(CardRow.favourites)))
            .dx,
      ),
      reason: 'order of the switch buttons',
    );
    expect(favourites, recent, reason: 'one line of switch buttons');
    expect(templates, recent, reason: 'one line of switch buttons');
    expect(
      tester
          .getTopLeft(find.byKey(ListKeys.switchButton(CardRow.favourites)))
          .dx,
      lessThan(
        tester
            .getTopLeft(find.byKey(ListKeys.switchButton(CardRow.templates)))
            .dx,
      ),
    );
    expect(find.text('Rezept'), findsOneWidget, reason: 'the button, B4');
  });

  testWidgets('B24: no heading above the row; no strip "Ohne Rezept", no '
      'tile "Frei kochen" line; one row of cards at a time', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [
        listRecipe('sha', 'Shakshuka', kcal: 324),
        listVorlage('por', 'Porridge'),
      ],
    );
    app.listOptions();
    await app.start(tester);

    expect(textIgnoringCase('Ohne Rezept'), findsNothing);
    expect(find.text('Favoriten'), findsOneWidget, reason: 'the switch only');
    expect(find.text('Vorlagen'), findsOneWidget, reason: 'the switch only');
    // "Zuletzt gekocht" stands on the switch and on the sort button only.
    for (final element in find.text('Zuletzt gekocht').evaluate()) {
      final inSwitch = find
          .ancestor(
            of: find.byWidget(element.widget),
            matching: find.byKey(ListKeys.switchButton(CardRow.recent)),
          )
          .evaluate()
          .isNotEmpty;
      final inSort = find
          .ancestor(
            of: find.byWidget(element.widget),
            matching: find.byKey(ListKeys.sort),
          )
          .evaluate()
          .isNotEmpty;
      expect(
        inSwitch || inSort,
        isTrue,
        reason: 'no heading "Zuletzt gekocht"',
      );
    }
    expect(find.byKey(ListKeys.cards), findsOneWidget, reason: 'one row only');
    expect(
      find.byKey(ListKeys.newTemplate),
      findsNothing,
      reason:
          'B30: tile '
          'only in the row "Vorlagen"',
    );
  });
}
