import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // Says [said] by voice, as the cook does at a step.
  Future<void> sayInGuide(
    WidgetTester tester,
    KochmodusCookingHarness harness,
    String said,
  ) async {
    await tapSpeak(tester, harness);
    harness.voice.say(said);
    await harness.idle(tester);
  }

  // The switch "Schritt | Zutaten": "Zutaten" is the text of its right half.
  Future<void> showList(WidgetTester tester) =>
      tapText(tester, harness, 'Zutaten');

  group('K42: the switch "Schritt | Zutaten" stays in place', () {
    testWidgets('K42: the list says "10 Zutaten" and the switch stands where '
        'it stood on the step', (tester) async {
      await openExample(tester, harness, at: 3, ignored: {kuemmel});
      final before = (
        tester.getTopLeft(find.text('Schritt')),
        tester.getTopLeft(find.text('Zutaten')),
      );

      await showList(tester);

      expect(find.text('10 Zutaten'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Schritt')), before.$1);
      expect(tester.getTopLeft(find.text('Zutaten')), before.$2);
    });

    testWidgets('K42: every line of the cooking is in the list', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3, ignored: {kuemmel});

      await showList(tester);

      for (final food in [
        'Reis',
        'Spitzkohl',
        'Zwiebel',
        'Möhren',
        'Hack',
        'Knoblauch',
        'Paprikapulver',
        'Kümmel',
        'Sojasoße',
      ]) {
        expect(
          find.textContaining(food, findRichText: true),
          findsWidgets,
          reason: food,
        );
      }
    });

    testWidgets('K42: under a line stand the steps that use it', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3, ignored: {kuemmel});

      await showList(tester);

      expect(
        find.textContaining('Schritt 1, 7'),
        findsOneWidget,
        reason: 'Reis',
      );
      // Spitzkohl and Möhren, both in steps 2 and 5.
      expect(find.textContaining('Schritt 2, 5'), findsNWidgets(2));
      expect(find.textContaining('Schritt 2, 4'), findsOneWidget);
      expect(find.textContaining('Schritt 3'), findsNWidgets(2));
    });

    testWidgets('K42: a left-out line says "weggelassen · Schritt 4"', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3, ignored: {kuemmel});

      await showList(tester);

      expect(textExactly('weggelassen · Schritt 4'), findsOneWidget);
    });

    testWidgets('K42: a line that no step uses says no "Schritt"', (
      tester,
    ) async {
      final recipe = kochenRecipe(lines: [...kochenLines, '1 Prise Muskat']);
      // A start stores a line that does not count by its text as ignored,
      // without a Vorrat item (cookLineNotCounted).
      await openKochen(
        tester,
        harness,
        recipe,
        kochenRun(recipe, at: 3, ignored: {kochenLines.length}),
      );

      await showList(tester);

      expect(find.text('11 Zutaten'), findsOneWidget);
      // The ten lines that steps use name them; the eleventh does not.
      final named = RegExp(r'Schritt \d+(, \d+)*$');
      final texts = [
        for (final text in tester.widgetList<Text>(find.byType(Text)))
          if (named.hasMatch(text.data ?? '')) text.data,
      ];
      expect(texts, hasLength(10));
      // "1 Prise Muskat" is left out in an old stored cooking and read by its
      // text (K40, P43): its state says "nicht gewogen".
      expect(find.textContaining('nicht gewogen'), findsOneWidget);
      expect(find.textContaining('nicht gewogen · Schritt'), findsNothing);
    });

    testWidgets('K42: "Schritt" shows step 4 again, the bar marks "4" all '
        'the time', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, at: 3);
        expect(isMarked(tester, '4'), isTrue);

        await showList(tester);
        expect(isMarked(tester, '4'), isTrue);

        await tapText(tester, harness, 'Schritt');
        expect(onStep(4), findsOneWidget);
        expect(isMarked(tester, '4'), isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('K42: the bar keeps 1 to 7, and the buttons stay', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3);

      await showList(tester);

      expect(barPlaces(tester), [
        'Bereitlegen',
        'Utensilien',
        ...numbered(7),
        'Portionen',
      ]);
      expect(find.byKey(KochmodusVoiceBar.speakKey), findsOneWidget);
      expect(find.text('Schreiben'), findsNothing);
      for (final text in ['Zurück', 'Nächster Schritt']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('K42: a line said while cooking stands in the list too', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3);
      await sayInGuide(tester, harness, 'Petersilie');

      await showList(tester);

      expect(find.text('11 Zutaten'), findsOneWidget);
      expect(
        find.textContaining('Petersilie', findRichText: true),
        findsWidgets,
      );
    });

    testWidgets('K42: the list has "Timer" under the last ingredient, and it '
        'opens the timer sheet', (tester) async {
      await openExample(tester, harness, at: 3);
      await showList(tester);

      expect(find.text('Timer'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Timer')).dy,
        greaterThan(
          tester
              .getTopLeft(
                find.textContaining('Sojasoße', findRichText: true).first,
              )
              .dy,
        ),
      );
      await tapText(tester, harness, 'Timer');

      expect(find.byKey(KochmodusTimerSheet.choiceKey(0)), findsOneWidget);
    });

    testWidgets('K42: no list icon, on the step and in the list', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3);
      expect(find.byIcon(Icons.list_rounded), findsNothing);

      await showList(tester);

      expect(find.byIcon(Icons.list_rounded), findsNothing);
    });

    testWidgets('K42: the switch has "Schritt" chosen on the step and '
        '"Zutaten" in the list', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, at: 3);

        bool chosen(String label) =>
            tester.getSemantics(find.text(label)).flagsCollection.isSelected ==
            Tristate.isTrue;
        expect(chosen('Schritt'), isTrue);
        expect(chosen('Zutaten'), isFalse);

        await showList(tester);

        expect(chosen('Zutaten'), isTrue);
        expect(chosen('Schritt'), isFalse);
      } finally {
        handle.dispose();
      }
    });
  });
}
