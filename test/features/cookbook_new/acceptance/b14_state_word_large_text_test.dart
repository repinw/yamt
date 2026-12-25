// B14 and F21: at a large text the state word of a line of a running cooking
// stands under the food, so the row neither overflows nor breaks a word.
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_row.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient_tile.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';

const _food = 'Kümmel';

const _line = RecipeIngredientLine(
  ingredient: '400 g $_food',
  isIgnored: false,
  row: RecipeIngredientRow(
    text: '400 g $_food',
    requirement: TemplateIngredientRequirement(
      amount: 400,
      unit: TemplateIngredientUnit.gram,
      name: _food,
    ),
  ),
);

const _long = 'Hähnchenbrustfilet';

const _longLine = RecipeIngredientLine(
  ingredient: '500 g $_long',
  isIgnored: false,
  row: RecipeIngredientRow(
    text: '500 g $_long',
    requirement: TemplateIngredientRequirement(
      amount: 500,
      unit: TemplateIngredientUnit.gram,
      name: _long,
    ),
  ),
);

const _states = <String, RecipeLineState>{
  'bereit': RecipeLineAssigned(_food, (
    amount: 750,
    unit: InventoryAmountUnit.gram,
  )),
  '300 g da · 100 g im Einkauf': RecipeLineAssigned(
    _food,
    (amount: 300, unit: InventoryAmountUnit.gram),
    rest: (amount: 100, unit: InventoryAmountUnit.gram),
  ),
  'im Einkauf': RecipeLineShopping(_food),
  'offen': RecipeLineOpen(_food),
  'weggelassen': RecipeLineIgnored(_food),
  'nicht gewogen': RecipeLineIgnored(_food, notCounted: true),
};

/// The row as the recipe page shows it on a screen 320 wide.
Future<void> _pump(
  WidgetTester tester,
  RecipeLineState state, {
  required double textScale,
  double width = 320,
  RecipeIngredientLine line = _line,
}) async {
  tester.view
    ..physicalSize = Size(width, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            children: [
              RecipeIngredientTile(line: line, state: state, onTap: () {}),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Fails if a word of a text of the row stands on two lines.
void _expectNoWordBroken(WidgetTester tester, {Set<String> except = const {}}) {
  final texts = find.descendant(
    of: find.byType(RecipeIngredientTile),
    matching: find.byType(RichText),
  );
  for (final render in texts.evaluate().map(
    (e) => e.renderObject! as RenderParagraph,
  )) {
    final read = plainWords(render.text.toPlainText());
    for (final word in RegExp(r'[^\s]+').allMatches(read)) {
      if (except.contains(word[0])) continue;
      final lines = render
          .getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
          )
          .map((box) => ((box.top + box.bottom) / 2).round())
          .toSet();
      expect(lines.length, 1, reason: '"${word[0]}" of "$read" is broken');
    }
  }
}

Finder _text(String text) => paragraphOf(text);

void main() {
  // The test font is one em wide per glyph, far wider than the real one.
  setUpAll(loadRealFonts);

  for (final scale in [1.3, 2.0]) {
    group('B14 at text scale $scale and 320 wide', () {
      for (final MapEntry(key: word, value: state) in _states.entries) {
        testWidgets('"$word" stands under the food, nothing overflows and no '
            'word breaks', (tester) async {
          await _pump(tester, state, textScale: scale);

          expect(tester.takeException(), isNull);
          _expectNoWordBroken(tester);
          final food = tester.getRect(_text('400 g $_food'));
          final shown = tester.getRect(_text(word));
          expect(shown.left, food.left);
          expect(shown.top, greaterThanOrEqualTo(food.bottom));
        });
      }

      testWidgets('the word stands above "statt …" and "Im Rezept …"', (
        tester,
      ) async {
        await _pump(
          tester,
          const RecipeLineOpen(
            _food,
            swappedTo: 'Anis',
            own: (amount: 300, unit: null),
          ),
          textScale: scale,
        );

        final word = tester.getRect(_text('offen'));
        expect(
          word.bottom,
          lessThanOrEqualTo(tester.getRect(_text('statt $_food')).top),
        );
        expect(
          word.bottom,
          lessThanOrEqualTo(tester.getRect(_text('Im Rezept 400 g')).top),
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  // A food that is one long word: the food itself may not fit in a line, but
  // no state word breaks or is cut, and nothing overflows.
  for (final scale in [1.3, 2.0]) {
    for (final MapEntry(key: word, value: state) in {
      'bereit': const RecipeLineAssigned(_long, (
        amount: 750,
        unit: InventoryAmountUnit.gram,
      )),
      'offen': const RecipeLineOpen(_long),
      'weggelassen': const RecipeLineIgnored(_long),
      'im Einkauf': const RecipeLineShopping(_long),
    }.entries) {
      testWidgets('B14: "500 g $_long" at $scale: "$word" stands under the '
          'food, whole', (tester) async {
        await _pump(tester, state, textScale: scale, line: _longLine);

        expect(tester.takeException(), isNull);
        _expectNoWordBroken(tester, except: {'500', 'g', _long});
        final food = tester.getRect(_text('500 g $_long'));
        final shown = tester.getRect(_text(word));
        expect(shown.left, food.left);
        expect(shown.top, greaterThanOrEqualTo(food.bottom));
        expect(shown.right, lessThanOrEqualTo(320));
      });
    }
  }

  // B14 (changed 2026-12-25): where amount and food fit on one line only
  // without the state word, the state stands under the food at every text
  // size; never "600 ml" alone with "Gemüsebrühe" on the next line.
  const brothLine = RecipeIngredientLine(
    ingredient: '600 ml Gemüsebrühe',
    isIgnored: false,
    row: RecipeIngredientRow(
      text: '600 ml Gemüsebrühe',
      requirement: TemplateIngredientRequirement(
        amount: 600,
        unit: TemplateIngredientUnit.milliliter,
        name: 'Gemüsebrühe',
      ),
    ),
  );
  for (final width in [300.0, 320.0, 360.0]) {
    testWidgets('B14: "600 ml Gemüsebrühe" at $width wide and the normal '
        'text size: amount and food on one line, "weggelassen" under it', (
      tester,
    ) async {
      await _pump(
        tester,
        const RecipeLineIgnored('Gemüsebrühe'),
        textScale: 1,
        width: width,
        line: brothLine,
      );

      expect(tester.takeException(), isNull);
      final render = tester.renderObject<RenderParagraph>(
        _text('600 ml Gemüsebrühe'),
      );
      final length = render.text.toPlainText().length;
      final lines = render
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: length),
          )
          .map((box) => box.top.round())
          .toSet();
      expect(lines, hasLength(1), reason: '"600 ml" stands alone.');
      final food = tester.getRect(_text('600 ml Gemüsebrühe'));
      final shown = tester.getRect(_text('weggelassen'));
      expect(shown.left, food.left);
      expect(shown.top, greaterThanOrEqualTo(food.bottom));
    });
  }

  testWidgets('B14: at the normal text size the word stands beside the food', (
    tester,
  ) async {
    await _pump(tester, _states['bereit']!, textScale: 1, width: 400);

    final food = tester.getRect(_text('400 g $_food'));
    final shown = tester.getRect(_text('bereit'));
    expect(shown.left, greaterThan(food.right - 1));
  });
}
