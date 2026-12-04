// B1-B3: the Kochbuch page.
//
// Red for the right reason: today the strip is headed "Vorlagen" with the
// caption "Aus dem Vorrat", it has no tile "Frei kochen", and the header
// holds a tool "Neu".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';

void main() {
  testWidgets(
    'B1: the strip under "Ohne Rezept" starts with "Frei kochen", then '
    '"Neue Vorlage", then the saved Vorlagen',
    (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [preparedMealTestData(id: 'v1', name: 'Reisschüssel')],
      );
      await app.start(tester);

      expect(find.byType(CookbookPage), findsOneWidget);
      expect(textIgnoringCase('Ohne Rezept'), findsOneWidget);
      expect(find.text('Frei kochen'), findsOneWidget);
      expect(find.text('Zutaten sagen oder schreiben'), findsOneWidget);
      expect(find.text('Neue Vorlage'), findsOneWidget);
      expect(find.text('aus dem Vorrat kombinieren'), findsOneWidget);
      expect(find.text('Reisschüssel'), findsOneWidget);

      final free = tester.getTopLeft(find.text('Frei kochen')).dx;
      final created = tester.getTopLeft(find.text('Neue Vorlage')).dx;
      final vorlage = tester.getTopLeft(find.text('Reisschüssel')).dx;
      expect(free, lessThan(created), reason: '"Frei kochen" leads the strip');
      expect(created, lessThan(vorlage), reason: 'Vorlagen follow the tile');
    },
  );

  testWidgets('B2: the tile "Frei kochen" starts free cooking', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    expect(find.byType(CookbookPage), findsOneWidget);

    await app.tapText(tester, 'Frei kochen');

    expect(find.byType(KochmodusPage), findsOneWidget);
  });

  testWidgets('B3: the header has no "Neu"', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [savedRecipe(name: 'Nudelsalat')],
    );
    await app.start(tester);

    // The page has loaded: its title and a recipe card stand there.
    expect(find.text('Kochbuch'), findsWidgets);
    expect(find.text('Nudelsalat'), findsOneWidget);
    expect(find.text('Neu'), findsNothing);
    expect(find.byTooltip('Neu'), findsNothing);
  });
}
