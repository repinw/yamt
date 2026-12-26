// K85: the foot of a step is one row: a small microphone "Sprechen", "Zurück",
// "Nächster Schritt". No "Schreiben" and no tip line on a step; the cooking
// list keeps "Sprechen" and "Schreiben" as words.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';
import 'step_text_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  // The real font: the test font is wider than any phone shows.
  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  final mic = find.byKey(KochmodusVoiceBar.speakKey);
  const examples =
      'Sag zum Beispiel „weiter“, „Timer 5 Minuten“ oder „200 g Reis“.';

  void expectOneRow(WidgetTester tester, Finder next) {
    final micBox = tester.getRect(mic);
    final back = tester.getRect(find.text('Zurück'));
    final nextBox = tester.getRect(next);
    expect(micBox.right, lessThanOrEqualTo(back.left), reason: 'mic, Zurück');
    expect(back.right, lessThanOrEqualTo(nextBox.left), reason: 'Zurück, next');
    for (final box in [back, nextBox]) {
      expect(
        (box.center.dy - micBox.center.dy).abs(),
        lessThan(micBox.height),
        reason: 'one row: $box beside $micBox',
      );
    }
  }

  // The colours the microphone shows: icon and plates inside its button.
  List<Color?> looks(WidgetTester tester) => [
    for (final icon in tester.widgetList<Icon>(
      find.descendant(of: mic, matching: find.byType(Icon)),
    ))
      icon.color ?? IconTheme.of(tester.element(find.byWidget(icon))).color,
    for (final material in tester.widgetList<Material>(
      find.descendant(of: mic, matching: find.byType(Material)),
    ))
      material.color,
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(of: mic, matching: find.byType(DecoratedBox)),
    ))
      if (box.decoration case BoxDecoration(:final color)) color,
  ];

  testWidgets('K85: step 4: the foot is one row, microphone, "Zurück", '
      '"Nächster Schritt"', (tester) async {
    await openExample(tester, harness, at: 3);

    expect(mic, findsOneWidget);
    expect(find.text('Zurück'), findsOneWidget);
    expectOneRow(tester, find.text('Nächster Schritt'));
  });

  testWidgets('K85: the last step has "Fertig · Portionieren" in that row', (
    tester,
  ) async {
    await openExample(tester, harness, at: 6);

    expectOneRow(tester, find.text('Fertig · Portionieren'));
  });

  testWidgets('K85: there is no "Schreiben" and no tip under the tiles on a '
      'step', (tester) async {
    await openExample(tester, harness, at: 3);

    expect(find.text('Schreiben'), findsNothing);
    expect(find.byKey(KochmodusVoiceBar.typeKey), findsNothing);
    expect(find.textContaining('Tipp auf eine Zutat'), findsNothing);
    expect(find.text('Sprechen'), findsNothing, reason: 'a microphone only');
  });

  testWidgets('K85: a screen reader reads the microphone as "Sprechen"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await openExample(tester, harness, at: 3);

      expect(find.bySemanticsLabel('Sprechen'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('K85: a tap on the microphone: accent colour, listening, the '
      'examples above the row; a second tap undoes it', (tester) async {
    await openExample(tester, harness, at: 3);
    final before = looks(tester);

    await tapSpeak(tester, harness);

    expect(looks(tester), isNot(before), reason: 'the accent colour');
    expect(find.text(examples), findsOneWidget);
    expect(find.text('Wir hören zu'), findsNothing);
    expect(
      tester.getBottomLeft(find.text(examples)).dy,
      lessThanOrEqualTo(tester.getTopLeft(mic).dy),
      reason: 'the examples stand above the row',
    );

    await tapSpeak(tester, harness);

    expect(find.text(examples), findsNothing);
    expect(looks(tester), before, reason: 'the microphone looks as before');
  });

  testWidgets('K85: "200 g Reis" said: "Gehört: 200 g Reis" stands above the '
      'row', (tester) async {
    await openExample(tester, harness, at: 3);

    await sayAmount(tester, harness, '200 g Reis');

    expect(find.text('Gehört: 200 g Reis'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Gehört: 200 g Reis')).dy,
      lessThanOrEqualTo(tester.getTopLeft(mic).dy),
    );
  });

  testWidgets('K85: the view "Zutaten" has the same foot row', (tester) async {
    await openExample(tester, harness, at: 3);

    await tapText(tester, harness, 'Zutaten');

    expect(mic, findsOneWidget);
    expect(find.text('Schreiben'), findsNothing);
    expectOneRow(tester, find.text('Nächster Schritt'));
  });

  testWidgets('K85: the timer card stands above the foot row (K57)', (
    tester,
  ) async {
    await openExample(tester, harness, at: 3);
    await tapText(tester, harness, '2 Min starten');

    expect(find.byType(KochmodusTimerBar), findsOneWidget);
    expect(
      tester.getRect(find.byType(KochmodusTimerBar)).bottom,
      lessThanOrEqualTo(tester.getTopLeft(mic).dy + 0.5),
    );
  });

  testWidgets('K85: the cooking list keeps "Sprechen" and "Schreiben" as '
      'words', (tester) async {
    await openExample(tester, harness, withGuide: false);
    await tapPlace(tester, harness, 'Kochen');

    expect(find.text('Sprechen'), findsOneWidget);
    expect(find.text('Schreiben'), findsOneWidget);
  });

  testWidgets('K85: where the row does not fit (360 wide, text size 1.5) the '
      'microphone stands above "Zurück" and the main button', (tester) async {
    await openLook(tester, harness, at: 3, width: 360, textScale: 1.5);

    expect(tester.takeException(), isNull);
    final micBox = tester.getRect(mic);
    for (final text in ['Zurück', 'Nächster Schritt']) {
      final box = tester.getRect(find.text(text));
      expect(micBox.bottom, lessThanOrEqualTo(box.top), reason: 'above $text');
    }
  });

  testWidgets('K85: at 360 wide and text size 1.3 on the last step '
      '"Fertig · Portionieren" breaks only between words', (tester) async {
    await openLook(tester, harness, at: 6, width: 360, textScale: 1.3);

    expect(tester.takeException(), isNull);
    final label = paragraphOf('Fertig · Portionieren');
    expect(label, findsOneWidget);
    final render = tester.renderObject<RenderParagraph>(label);
    final words = plainWords(render.text.toPlainText());
    for (final word in ['Fertig', 'Portionieren']) {
      final at = words.indexOf(word);
      expect(at, isNot(-1), reason: '"$word" is in "$words"');
      final lines = render
          .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: at + word.length),
          )
          .map((box) => ((box.top + box.bottom) / 2).round())
          .toSet();
      expect(lines.length, 1, reason: '"$word" stands whole on one line');
    }
    expectShownInFull(tester, label);
  });
}
