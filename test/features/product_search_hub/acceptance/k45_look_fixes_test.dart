import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const _scanButton = Key('product_search_hub_search_barcode_action');
const _emptyLine = 'Hier erscheinen später deine letzten Lebensmittel.';

FoodLabelColors _colors(WidgetTester tester) =>
    FoodLabelColors.of(tester.element(find.byKey(searchFieldKey)));

Color? _background(ButtonStyle? style) =>
    style?.backgroundColor?.resolve(const <WidgetState>{});

Color? _foreground(ButtonStyle? style) =>
    style?.foregroundColor?.resolve(const <WidgetState>{});

ButtonStyle? _plusStyle(WidgetTester tester, String name) => tester
    .widget<IconButton>(
      find.descendant(of: rowOf(name), matching: find.byType(IconButton)),
    )
    .style;

ButtonStyle? _scanStyle(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(_scanButton)).style;

void main() {
  setUpAll(loadAppFonts);

  searchTest('K45: the check mark is a circle in the accent colour with a '
      'dark check, the plus stays grey', (tester) async {
    await openCollecting(
      tester,
      essen,
      theme: AppTheme.light(),
      vorrat: [
        vorratFood('Apfel', manual: true),
        vorratFood('Reis', manual: true),
      ],
    );
    final colors = _colors(tester);
    await collect(tester, 'Apfel');

    expect(find.bySemanticsLabel('Apfel ist dabei'), findsOneWidget);
    expect(_background(_plusStyle(tester, 'Apfel')), colors.accent);
    expect(_foreground(_plusStyle(tester, 'Apfel')), colors.onAccent);
    expect(_background(_plusStyle(tester, 'Reis')), colors.track);
  });

  searchTest('K46: the scan button is green until something is collected, '
      'then neutral on the surface of the search field', (tester) async {
    await openCollecting(
      tester,
      essen,
      theme: AppTheme.light(),
      vorrat: [vorratFood('Apfel', manual: true)],
    );
    final colors = _colors(tester);
    expect(_background(_scanStyle(tester)), colors.accent);
    await typeSearch(tester, 'Apfel');
    expect(_background(_scanStyle(tester)), colors.accent);

    await collect(tester, 'Apfel');

    expect(_background(_scanStyle(tester)), colors.tile);
    expect(_foreground(_scanStyle(tester)), colors.ink);
  });

  for (final width in [360.0, 411.0]) {
    searchTest('K47: at text size 2.0 the kcal stand below every name, in '
        '"Zuletzt" and in the hits, ${width.round()} dp', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        theme: AppTheme.light(),
        width: width,
        textScale: 2,
        vorrat: [vorratFood('Brot', manual: true)],
        hits: [hit('Brot', brand: 'Harry', nutrition: fullLabel(212))],
      );
      void expectBelow(String name, String kcal) {
        final row = rowOf(name);
        final nameRect = tester.getRect(
          find.descendant(of: row, matching: find.text(name)),
        );
        final kcalRect = tester.getRect(
          find.descendant(of: row, matching: find.text(kcal)),
        );
        expect(
          kcalRect.top,
          greaterThanOrEqualTo(nameRect.bottom - 0.5),
          reason: 'the kcal stand below "$name"',
        );
        expect(kcalRect.left, closeTo(nameRect.left, 0.5));
      }

      expectBelow('Brot', '60 kcal');
      await typeSearch(tester, 'Brot');
      expectBelow('Brot', '60 kcal');
      expectBelow('Harry', '212 kcal');
      expect(tester.takeException(), isNull);
    });
  }

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K48: an empty "Zuletzt" is one quiet line without heading '
        '($way)', (tester) async {
      await openSearch(tester, ways[way]!, theme: AppTheme.light());

      expect(find.text(_emptyLine), findsOneWidget);
      expect(find.text('Zuletzt'), findsNothing);
      expect(find.text('je 100 g'), findsNothing);
      expect(
        tester.widget<Text>(find.text(_emptyLine)).style?.color,
        _colors(tester).muted,
      );
    });
  }

  searchTest('K48: while something is collected, nothing stands in an empty '
      '"Zuletzt"', (tester) async {
    await openCollecting(
      tester,
      essen,
      theme: AppTheme.light(),
      hits: [hit('Brot', brand: 'Harry', nutrition: fullLabel(212))],
    );
    await typeSearch(tester, 'Brot');
    await collect(tester, 'Harry');

    // Collecting emptied the field, so "Zuletzt" shows again.
    expect(find.text('Noch etwas?'), findsOneWidget);
    expect(barOf(1), findsWidgets);
    expect(find.text(_emptyLine), findsNothing);
    expect(find.text('Zuletzt'), findsNothing);
    expect(find.text('je 100 g'), findsNothing);
  });

  test('K48: the line in English', () {
    expect(
      lookupAppLocalizations(const Locale('en'))
          .productSearchHubRecentlySelectedEmptyState,
      'Your latest foods will show up here.',
    );
  });

  searchTest('K49: at text size 1.0 on 411 dp the hint stands on one line, '
      'beside "Scannen" and the microphone', (tester) async {
    await openSearch(tester, ways['Essen']!, theme: AppTheme.light());
    const text = 'Was hast du gegessen?';
    final hint = find.text(text);
    expectTextWhole(tester, hint);
    final lineTops = tester
        .renderObject<RenderParagraph>(hint)
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: text.length),
        )
        .map((box) => box.top)
        .toSet();

    expect(lineTops, hasLength(1), reason: 'the hint does not wrap');
    expect(find.text('Scannen'), findsOneWidget);
    expect(
      find.byKey(const Key('product_search_hub_voice_search_button')),
      findsOneWidget,
    );
    for (final label in ['Zurück', 'Scannen']) {
      final size = tester.getSemantics(find.bySemanticsLabel(label).first);
      expect(size.rect.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.rect.height, greaterThanOrEqualTo(48), reason: label);
    }
  });
}
