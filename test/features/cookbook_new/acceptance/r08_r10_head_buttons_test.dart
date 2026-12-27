// R8, R9, R10 (changed 2026-12-26, #1043 joins the recipe page): on the photo
// of the head the top row reads "Zurück", then at the right the heart (R9),
// "Planen" with its word (R10), and the menu "⋯" with "Bearbeiten" above
// "Entfernen" (R8); B45 for the heart, P1 and P3 for what "Planen" does.
//
// Keys the builder must give: `recipe-hero` (the whole head),
// `recipe-favorite` (the heart), `recipe-plan`, `recipe-menu`,
// `recipe-edit`, `recipe-remove`. The keys of "Bearbeiten" and "Entfernen"
// stand on their menu entries.
//
// Red for the right reason today: the head holds only "Zurück" and "⋯"; no
// heart and no "Planen" stand on the photo.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';

const _favorite = ValueKey<String>('recipe-favorite');
const _plan = ValueKey<String>('recipe-plan');
const _hero = ValueKey<String>('recipe-hero');
const _edit = ValueKey<String>('recipe-edit');
const _remove = ValueKey<String>('recipe-remove');

Future<CookbookAcceptance> _open(
  WidgetTester tester, {
  bool pinned = false,
  bool vorlage = false,
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      if (vorlage)
        listVorlage('vor', 'Müsli-Bowl')
      else
        listRecipe('oat', 'Overnight Oats', kcal: 403, pinned: pinned),
    ],
  );
  app.listOptions();
  await app.start(tester);
  await app.openRecipe(tester, vorlage ? 'vor' : 'oat');
  return app;
}

Future<void> _openMenu(WidgetTester tester, CookbookAcceptance app) async {
  await tester.tap(find.byKey(recipeMenuKey));
  await app.settle(tester);
}

void main() {
  group('R8 the top row', () {
    testWidgets('R8: "Zurück" at the left, then at the right the heart, '
        '"Planen" with its word, and "⋯", all on the photo in one row', (
      tester,
    ) async {
      await _open(tester);

      final photo = tester.getRect(find.byKey(_hero));
      final parts = [
        find.byTooltip('Zurück'),
        find.byKey(_favorite),
        find.byKey(_plan),
        find.byKey(recipeMenuKey),
      ];
      for (final part in parts) {
        expect(part, findsOneWidget);
        expect(photo.contains(tester.getCenter(part)), isTrue, reason: '$part');
      }
      final xs = [for (final part in parts) tester.getCenter(part).dx];
      expect(xs, [...xs]..sort(), reason: 'left to right');
      final ys = [for (final part in parts) tester.getCenter(part).dy];
      expect(
        ys.reduce((a, b) => a > b ? a : b) - ys.reduce((a, b) => a < b ? a : b),
        lessThan(24),
        reason: 'one row',
      );
      expect(
        find.descendant(of: find.byKey(_plan), matching: find.text('Planen')),
        findsOneWidget,
        reason: 'the word beside its icon',
      );
      expect(find.byType(AppBar), findsNothing, reason: 'no second top bar');
    });

    testWidgets('R8: the menu holds "Bearbeiten" above "Entfernen", and no '
        '"Anpinnen" or "Abpinnen"', (tester) async {
      final app = await _open(tester);
      expect(find.byKey(_edit), findsNothing, reason: 'closed menu');

      await _openMenu(tester, app);

      expect(find.byKey(_edit), findsOneWidget);
      expect(find.byKey(_remove), findsOneWidget);
      expect(find.text('Bearbeiten'), findsOneWidget);
      expect(find.text('Entfernen'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(_edit)).dy,
        lessThan(tester.getTopLeft(find.byKey(_remove)).dy),
      );
      expect(find.text('Anpinnen'), findsNothing);
      expect(find.text('Abpinnen'), findsNothing);
    });

    testWidgets('R8: the page of a Vorlage: "Planen", no heart, no '
        '"Bearbeiten", no version button', (tester) async {
      final app = await _open(tester, vorlage: true);

      expect(find.byKey(_plan), findsOneWidget);
      expect(find.byKey(_favorite), findsNothing, reason: 'no heart (B45)');
      expect(
        find.byKey(const ValueKey<String>('recipe-version')),
        findsNothing,
      );
      await _openMenu(tester, app);
      expect(find.byKey(_edit), findsNothing);
      expect(find.text('Bearbeiten'), findsNothing);
      expect(find.text('Anpinnen'), findsNothing);
      expect(find.byKey(_remove), findsOneWidget, reason: 'the rest as today');
    });
  });

  group('R9 the heart', () {
    testWidgets('R9: an outline for a recipe that is no favourite; a tap '
        'fills it at once, without a question, a sheet or a message', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      expect(app.heartIsOn(tester, _favorite), isFalse);

      await tester.tap(find.byKey(_favorite));
      await app.settle(tester);

      expect(app.heartIsOn(tester, _favorite), isTrue);
      expect(app.saved('Overnight Oats')!.isPinned, isTrue);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      handle.dispose();
    });

    testWidgets('R9: a second tap makes it an outline again', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester, pinned: true);
      expect(app.heartIsOn(tester, _favorite), isTrue);

      await tester.tap(find.byKey(_favorite));
      await app.settle(tester);

      expect(app.heartIsOn(tester, _favorite), isFalse);
      expect(app.saved('Overnight Oats')!.isPinned, isFalse);
      handle.dispose();
    });

    testWidgets('R9: back in the Kochbuch the row has the filled heart and '
        'the recipe a card under "Favoriten"', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      await tester.tap(find.byKey(_favorite));
      await app.settle(tester);

      app.router.pop();
      await app.settle(tester);

      expect(app.heartIsOn(tester, ListKeys.rowHeart('oat')), isTrue);
      await app.chooseRow(tester, CardRow.favourites);
      expect(await app.cardIds(tester), ['oat']);
      handle.dispose();
    });

    testWidgets('R9/B45: a mark the server refuses goes back, with the '
        'message of B45', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      app.templates.failWrites = true;

      await tester.tap(find.byKey(_favorite));
      await app.settle(tester);

      expect(app.heartIsOn(tester, _favorite), isFalse);
      expect(
        find.text(
          'Wir konnten den Favoriten nicht speichern. Versuch es noch einmal.',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('R10 "Planen"', () {
    testWidgets('R10/P1: with values a tap opens "Für welche Tage?" with the '
        '14 days and the four meals', (tester) async {
      final app = await _open(tester);

      await tester.tap(find.byKey(_plan));
      await app.settle(tester);

      expect(PlanKeys.sheet, findsOneWidget);
      expect(find.text('Für welche Tage?'), findsOneWidget);
      expect(find.text('Nächste 14 Tage'), findsOneWidget);
      for (final meal in ['Frühstück', 'Mittagessen', 'Abendessen', 'Snack']) {
        expect(find.text(meal), findsOneWidget, reason: meal);
      }
    });

    testWidgets('R10/P1: a Vorlage opens the same sheet', (tester) async {
      final app = await _open(tester, vorlage: true);

      await tester.tap(find.byKey(_plan));
      await app.settle(tester);

      expect(PlanKeys.sheet, findsOneWidget);
      expect(find.text('Für welche Tage?'), findsOneWidget);
    });

    testWidgets('R10/P3: without values "Planen" shows but is locked, and '
        'stays in its place when the estimate arrives', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('pandan', 'Pandan-Kuchen')],
      );
      app.listOptions();
      app.estimate.hold();
      await app.start(tester);
      await app.openRecipe(tester, 'pandan');
      final before = tester.getRect(find.byKey(_plan));
      final heartBefore = tester.getRect(find.byKey(_favorite));
      expect(isEnabled(tester, 'Planen'), isFalse, reason: 'locked');
      expect(
        tester.getSemantics(find.byKey(_plan)).flagsCollection.isEnabled,
        Tristate.isFalse,
        reason: 'a screen reader reads it as not available',
      );
      await tester.tap(find.byKey(_plan), warnIfMissed: false);
      await app.settle(tester);
      expect(PlanKeys.sheet, findsNothing);

      app.estimate.release();
      await app.settle(tester);

      expect(isEnabled(tester, 'Planen'), isTrue);
      expect(tester.getRect(find.byKey(_plan)), before);
      expect(tester.getRect(find.byKey(_favorite)), heartBefore);
      handle.dispose();
    });
  });
}
