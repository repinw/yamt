// D1: "Entfernen" asks before a recipe or Vorlage leaves the Kochbuch.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_remove_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'list_harness.dart';
import 'rueckfrage_harness.dart';

void main() {
  group('D1 the question', () {
    testWidgets('D1: long press "Linsensuppe", "Entfernen" asks', (
      tester,
    ) async {
      final app = await openKochbuch(tester);

      await removeByLongPress(tester, app, 'Linsensuppe');

      expectRemoveQuestion(
        tester,
        title: 'Linsensuppe entfernen?',
        sentence: recipeSentence,
      );
      expect(
        app.saved('Linsensuppe'),
        isNotNull,
        reason: 'gone before "Entfernen"',
      );
    });

    testWidgets('D1: long press "Müsli-Bowl", "Entfernen" asks', (
      tester,
    ) async {
      final app = await openKochbuch(tester);

      await removeByLongPress(tester, app, 'Müsli-Bowl');

      expectRemoveQuestion(
        tester,
        title: 'Müsli-Bowl entfernen?',
        sentence: vorlageSentence,
      );
      expect(
        app.saved('Müsli-Bowl'),
        isNotNull,
        reason: 'gone before "Entfernen"',
      );
    });

    testWidgets('D1: "Entfernen" in the menu of the recipe page asks', (
      tester,
    ) async {
      final app = await openKochbuch(tester);

      await removeByPageMenu(tester, app);

      expectRemoveQuestion(
        tester,
        title: 'Linsensuppe entfernen?',
        sentence: recipeSentence,
      );
      expect(
        app.saved('Linsensuppe'),
        isNotNull,
        reason: 'gone before "Entfernen"',
      );
      expect(find.byType(RecipePage), findsOneWidget);
    });
  });

  group('D1 tap "Entfernen"', () {
    for (final row in [CardRow.recent, CardRow.favourites]) {
      testWidgets('D1: long press on its card in "${row.label}" asks, then '
          'removes with "Rückgängig"', (tester) async {
        final app = await openKochbuch(tester, onCards: true);
        await removeByLongPress(tester, app, 'Linsensuppe', inRow: row);
        expectRemoveQuestion(
          tester,
          title: 'Linsensuppe entfernen?',
          sentence: recipeSentence,
        );
        expect(app.saved('Linsensuppe'), isNotNull, reason: 'not yet gone');

        await tapRow(tester, app);

        expect(app.saved('Linsensuppe'), isNull);
        expect(find.byKey(ListKeys.card('recipe-1')), findsNothing);
        expect(find.text('Linsensuppe entfernt'), findsOneWidget);
        await app.tapText(tester, 'Rückgängig');
        expect(app.saved('Linsensuppe'), isNotNull);
        expect(find.byKey(ListKeys.card('recipe-1')), findsOneWidget);
      });
    }

    testWidgets('D1: long press way removes with "Rückgängig"', (tester) async {
      final app = await openKochbuch(tester);
      await removeByLongPress(tester, app, 'Linsensuppe');
      expectRemoveQuestion(
        tester,
        title: 'Linsensuppe entfernen?',
        sentence: recipeSentence,
      );

      await tapRow(tester, app);

      expect(app.saved('Linsensuppe'), isNull);
      expect(find.text('Linsensuppe entfernt'), findsOneWidget);
      expect(find.byKey(CookbookRemoveFlow.snackBarKey), findsOneWidget);
      await app.tapText(tester, 'Rückgängig');
      expect(app.saved('Linsensuppe'), isNotNull);
    });

    testWidgets('D1: Vorlage way removes with "Rückgängig"', (tester) async {
      final app = await openKochbuch(tester);
      await removeByLongPress(tester, app, 'Müsli-Bowl');
      expectRemoveQuestion(
        tester,
        title: 'Müsli-Bowl entfernen?',
        sentence: vorlageSentence,
      );

      await tapRow(tester, app);

      expect(app.saved('Müsli-Bowl'), isNull);
      expect(find.text('Müsli-Bowl entfernt'), findsOneWidget);
    });

    testWidgets('D1: recipe page way (menu) closes the page and removes', (
      tester,
    ) async {
      final app = await openKochbuch(tester);
      await removeByPageMenu(tester, app);
      expectRemoveQuestion(
        tester,
        title: 'Linsensuppe entfernen?',
        sentence: recipeSentence,
      );

      await tapRow(tester, app);

      expect(find.byType(RecipePage), findsNothing);
      expect(find.byType(CookbookPage), findsOneWidget);
      expect(app.saved('Linsensuppe'), isNull);
      expect(find.text('Linsensuppe entfernt'), findsOneWidget);
      await app.tapText(tester, 'Rückgängig');
      expect(app.saved('Linsensuppe'), isNotNull);
    });
  });

  for (final way in QuestionWayOut.values) {
    group('D1 ${way.name} on the question', () {
      testWidgets('D1: long press way changes nothing', (tester) async {
        final app = await openKochbuch(tester);
        await removeByLongPress(tester, app, 'Linsensuppe');
        expectRemoveQuestion(
          tester,
          title: 'Linsensuppe entfernen?',
          sentence: recipeSentence,
        );

        await leaveBy(tester, app, way);

        expect(find.text('Linsensuppe entfernen?'), findsNothing);
        expect(app.saved('Linsensuppe'), isNotNull);
        expect(find.byKey(ListKeys.row('recipe-1')), findsOneWidget);
        expect(find.text('Linsensuppe entfernt'), findsNothing);
      });

      for (final row in [CardRow.recent, CardRow.favourites]) {
        testWidgets('D1: long press way on its card in "${row.label}" '
            'changes nothing', (tester) async {
          final app = await openKochbuch(tester, onCards: true);
          await removeByLongPress(tester, app, 'Linsensuppe', inRow: row);
          expectRemoveQuestion(
            tester,
            title: 'Linsensuppe entfernen?',
            sentence: recipeSentence,
          );

          await leaveBy(tester, app, way);

          expect(app.saved('Linsensuppe'), isNotNull);
          expect(find.byKey(ListKeys.card('recipe-1')), findsOneWidget);
          expect(find.text('Linsensuppe entfernt'), findsNothing);
        });
      }

      testWidgets('D1: recipe page way leaves the page open', (tester) async {
        final app = await openKochbuch(tester);
        await removeByPageMenu(tester, app);
        expectRemoveQuestion(
          tester,
          title: 'Linsensuppe entfernen?',
          sentence: recipeSentence,
        );

        await leaveBy(tester, app, way);

        expect(find.text('Linsensuppe entfernen?'), findsNothing);
        expect(find.byType(RecipePage), findsOneWidget);
        expect(app.saved('Linsensuppe'), isNotNull);
        expect(find.text('Linsensuppe entfernt'), findsNothing);
      });
    });
  }
}
