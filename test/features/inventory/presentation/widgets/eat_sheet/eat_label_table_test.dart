import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/app_font_test_utils.dart';
import '../../../../../helpers/look_text_checks.dart';

const _eatenHeader = '1 Portion · geschätzt';

/// The text [words] of a Text, with every no-break space read as a space:
/// the table shows its eaten header with a no-break space after a number.
/// A header on two lines (K136) has a line break where the dot was.
Finder _text(String words) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (plainWords(widget.data ?? '') == plainWords(words) ||
          plainWords((widget.data ?? '').replaceFirst('\n', ' · ')) ==
              plainWords(words)),
  description: 'a text "$words"',
);

const _rows = [
  NutritionFactsRow(label: 'Energie', per100: '100 kcal', eaten: '250 kcal'),
  NutritionFactsRow(label: 'Fett', per100: '1 g', eaten: '3 g'),
];

Future<void> _pump(
  WidgetTester tester, {
  String? per100Header,
  String? eatenHeader = _eatenHeader,
  List<NutritionFactsRow> rows = _rows,
  double textScale = 1,
  bool boldText = false,
  double width = 411,
}) => tester.pumpWidget(
  MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 900),
        textScaler: TextScaler.linear(textScale),
        boldText: boldText,
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          child: EatLabelTable(
            rows: rows,
            eatenHeader: eatenHeader,
            per100Header: per100Header,
          ),
        ),
      ),
    ),
  ),
);

const _longRows = [
  NutritionFactsRow(
    label: 'Energie',
    per100: '1.849 kJ\n442 kcal',
    eaten: '1.849 kJ\n442 kcal',
  ),
  NutritionFactsRow(label: 'Kohlenhydrate', per100: '14,2 g', eaten: '178,5 g'),
  NutritionFactsRow(
    label: 'davon mehrfach ungesättigte Fettsäuren',
    per100: '3,5 g',
    eaten: '1.250,5 g',
    isPart: true,
  ),
];

/// Fails when a number with its unit stands on more than one line in any
/// text of the table. Returns how many such parts it checked.
int _expectNumbersWhole(WidgetTester tester) {
  final number = RegExp(r'\d[\d.,]*(?:[ \u00A0](?:kJ|kcal|g|ml))?');
  var checked = 0;
  for (final element
      in find
          .descendant(
            of: find.byType(EatLabelTable),
            matching: find.byType(RichText),
          )
          .evaluate()) {
    final render = element.renderObject! as RenderParagraph;
    final text = render.text.toPlainText();
    for (final match in number.allMatches(text)) {
      final lines = render
          .getBoxesForSelection(
            TextSelection(baseOffset: match.start, extentOffset: match.end),
          )
          .map((box) => ((box.top + box.bottom) / 2).round())
          .toSet();
      expect(lines.length, 1, reason: '"${match[0]}" in "$text" is broken');
      checked++;
    }
  }
  return checked;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('with a per-100 header the eaten header has its own width', (
    tester,
  ) async {
    await _pump(tester, per100Header: 'pro 100 g');

    expect(tester.getSize(_text(_eatenHeader)).width, AppFoodLabel.eatenColumn);
    expect(
      tester.getSize(find.text('pro 100 g')).width,
      AppFoodLabel.per100Column,
    );
  });

  testWidgets('without one the eaten column takes the per-100 width too', (
    tester,
  ) async {
    await _pump(tester);
    const whole =
        AppFoodLabel.per100Column +
        AppFoodLabel.labelColumnGap +
        AppFoodLabel.eatenColumn;

    expect(tester.getSize(_text(_eatenHeader)).width, whole);
    for (final value in ['250 kcal', '3 g']) {
      expect(tester.getSize(find.text(value)).width, whole);
    }
    expect(find.text('100 kcal'), findsNothing);
  });

  testWidgets('at text scale 1.3 the one-column header breaks only between '
      'words', (tester) async {
    await _pump(tester, textScale: 1.3);

    final header = _text(_eatenHeader);
    final box = tester.getSize(header);
    final text = tester.widget<Text>(header);
    final shown = text.data!;
    final style = DefaultTextStyle.of(tester.element(header)).style
        .merge(text.style);
    TextPainter painter(String value, {double maxWidth = double.infinity}) =>
        TextPainter(
          text: TextSpan(text: value, style: style),
          textDirection: TextDirection.ltr,
          textScaler: const TextScaler.linear(1.3),
        )..layout(maxWidth: maxWidth);

    // Every word fits the column whole, so a line can only end between words.
    for (final word in shown.split(' ')) {
      expect(painter(word).width, lessThanOrEqualTo(box.width), reason: word);
    }
    // Laid out at the column's width, each line ends at a space or the end.
    final wrapped = painter(shown, maxWidth: box.width);
    final lines = wrapped.computeLineMetrics();
    expect(box.height, closeTo(wrapped.height, 0.5));
    var offset = 0;
    for (var line = 0; line < lines.length - 1; line++) {
      offset = wrapped.getLineBoundary(TextPosition(offset: offset)).end;
      expect(shown[offset - 1], ' ', reason: 'line ${line + 1}');
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('a minimum value keeps its number with the unit at $scale', (
      tester,
    ) async {
      await _pump(
        tester,
        per100Header: 'Je 100 g',
        eatenHeader: 'mind. 178,5 g',
        rows: _longRows,
        textScale: scale,
        width: 360,
      );

      expect(tester.takeException(), isNull);
      expect(_expectNumbersWhole(tester), greaterThan(5));
    });

    testWidgets('an eaten header with number and unit stays whole at $scale', (
      tester,
    ) async {
      await _pump(
        tester,
        per100Header: 'Je 100 g',
        eatenHeader: 'Portion · 1.250 g',
        rows: _longRows,
        textScale: scale,
        width: 360,
      );

      expect(tester.takeException(), isNull);
      expect(_expectNumbersWhole(tester), greaterThan(5));
    });

    testWidgets('bold text at $scale breaks no number', (tester) async {
      await _pump(
        tester,
        per100Header: 'Je 100 g',
        eatenHeader: 'mind. 178,5 g',
        rows: _longRows,
        textScale: scale,
        boldText: true,
        width: 360,
      );

      expect(tester.takeException(), isNull);
      expect(_expectNumbersWhole(tester), greaterThan(5));
    });
  }

  testWidgets('very large text at 320 wide does not overflow or break a '
      'number', (tester) async {
    await _pump(
      tester,
      per100Header: 'Je 100 g',
      eatenHeader: 'Portion · 1.250 g',
      rows: _longRows,
      textScale: 3,
      width: 320,
    );

    expect(tester.takeException(), isNull);
    expect(_expectNumbersWhole(tester), greaterThan(5));
    // All lines of a stacked table use one scale: in every row, the
    // "davon" row included, the per-100 values end where the header ends.
    final header = tester.getRect(_text('Je 100 g')).right;
    for (final value in [
      _text('1.849 kJ\n442 kcal').first,
      _text('14,2 g'),
      _text('3,5 g'),
    ]) {
      expect(
        tester.getRect(value).right,
        closeTo(header, 0.5),
        reason: 'the per-100 value ends at the same x as its header',
      );
    }
  });

  testWidgets('without an eaten header the table shows its rows and no '
      'header text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: EatLabelTable(rows: _rows)),
      ),
    );

    expect(find.text(_eatenHeader), findsNothing);
    expect(find.text('Energie'), findsOneWidget);
    expect(find.text('250 kcal'), findsOneWidget);
    expect(find.text('3 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [360.0, 411.0]) {
    testWidgets('without an eaten header at 200 % on ${width.toInt()} dp the '
        'rows stand whole, stacked if needed, no number is broken', (
      tester,
    ) async {
      await _pump(
        tester,
        eatenHeader: null,
        rows: _longRows,
        textScale: 2,
        width: width,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Energie'), findsOneWidget);
      expect(find.byType(EatLabelTable), findsOneWidget);
      expect(_expectNumbersWhole(tester), greaterThan(0));
    });
  }
}
