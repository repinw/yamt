import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_row.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_row.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../helpers/recipe_ingredient_harness.dart';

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
              recipeIngredientRows([line], state: state, onTap: () {}),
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
    of: find.byType(AppIngredientRow),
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

Rect _rect(WidgetTester tester, String part) =>
    tester.getRect(find.byKey(Key('ingredient_${part}_recipe-0')));

void main() {
  // The test font is one em wide per glyph, far wider than the real one.
  setUpAll(loadRealFonts);

  for (final scale in [1.3, 2.0]) {
    group('B14 at text scale $scale and 320 wide', () {
      for (final MapEntry(key: word, value: state) in _states.entries) {
        testWidgets('"$word" stands under the food and the amount, nothing '
            'overflows and no word breaks', (tester) async {
          await _pump(tester, state, textScale: scale);

          expect(tester.takeException(), isNull);
          _expectNoWordBroken(tester);
          expect(recipeRowState(tester), word);
          final shown = _rect(tester, 'state');
          expect(
            shown.top,
            greaterThanOrEqualTo(_rect(tester, 'name').bottom - 1),
          );
          expect(
            shown.top,
            greaterThanOrEqualTo(_rect(tester, 'amount').bottom - 1),
          );
          expect(shown.right, lessThanOrEqualTo(320));
        });
      }

      testWidgets('a long food: the state is whole under it', (tester) async {
        await _pump(
          tester,
          const RecipeLineShopping(_long),
          textScale: scale,
          line: _longLine,
        );

        expect(tester.takeException(), isNull);
        _expectNoWordBroken(tester, except: {_long});
        expect(
          _rect(tester, 'state').top,
          greaterThanOrEqualTo(_rect(tester, 'name').bottom - 1),
        );
      });
    });
  }

  for (final width in [320.0, 360.0, 400.0]) {
    testWidgets('B14: at $width wide and the normal text size the state '
        'stands under the amount, both at the same right edge', (tester) async {
      await _pump(tester, _states['offen']!, textScale: 1, width: width);

      final amount = _rect(tester, 'amount');
      final state = _rect(tester, 'state');
      expect(amount.left, greaterThan(_rect(tester, 'name').left));
      expect(state.top, greaterThanOrEqualTo(amount.bottom - 1));
      expect(state.right, moreOrLessEquals(amount.right, epsilon: 1));
    });
  }

  testWidgets('B14: "statt …" and "Im Rezept …" stand under the state, at the '
      'left', (tester) async {
    await _pump(
      tester,
      const RecipeLineOpen(
        _food,
        swappedTo: 'Anis',
        own: (amount: 300, unit: null),
      ),
      textScale: 1,
    );

    final state = _rect(tester, 'state');
    for (final note in ['statt $_food', 'Im Rezept 400 g']) {
      final shown = tester.getRect(paragraphOf(note));
      expect(shown.top, greaterThanOrEqualTo(state.top));
      expect(shown.left, _rect(tester, 'name').left);
    }
  });
}
