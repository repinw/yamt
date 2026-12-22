import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_amount_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'k58_k59_support.dart';

// Source: K62 in lib/features/inventory/CRITERIA.md (#1100).

/// 100 g of the food of this test, so that 1000 g gives the long values.
const ({
  double kcal,
  double fat,
  double saturated,
  double polyunsaturated,
  double carbs,
  double sugar,
  double fiber,
  double protein,
  double salt,
})
_per100 = (
  kcal: 44.2,
  fat: 17.848,
  saturated: 6.1,
  polyunsaturated: 3.5,
  carbs: 49.78,
  sugar: 12.34,
  fiber: 8.1,
  protein: 9.9,
  salt: 1.2,
);

/// The phone widths: a narrow one and a usual one.
const _widths = [360.0, 411.0];

final Finder _table = find.byType(EatLabelTable);

/// The paragraph of the table that has [part] as one of its lines.
Finder _valueOf(String part) => paragraphWhere(
  (words) => words.split('\n').contains(part),
  within: _table,
  description: 'a paragraph with the line "$part"',
);

/// One text line count of [part] inside [render].
int _linesOf(RenderParagraph render, String part) {
  final words = plainWords(render.text.toPlainText());
  final start = words.indexOf(part);
  expect(start, isNot(-1), reason: '"$part" is in "$words"');
  return render
      .getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + part.length),
      )
      .map((box) => ((box.top + box.bottom) / 2).round())
      .toSet()
      .length;
}

/// Fails for every number with its unit, in any text of the table, that
/// stands on more than one line. Reads the lines of the real layout: a part
/// that is too wide for its column breaks there, so it fails here, too.
int _expectNumbersWhole(WidgetTester tester) {
  var checked = 0;
  final number = RegExp(r'\d[\d.,]*(?: (?:kJ|kcal|g|ml))?');
  final paragraphs = find.descendant(
    of: _table,
    matching: find.byType(RichText),
  );
  for (final element in paragraphs.evaluate()) {
    final render = element.renderObject! as RenderParagraph;
    final words = plainWords(render.text.toPlainText());
    for (final match in number.allMatches(words)) {
      checked++;
      expect(
        _linesOf(render, match.group(0)!),
        1,
        reason:
            '"${match.group(0)}" is split across several lines in '
            '"${words.replaceAll('\n', ' / ')}"',
      );
    }
  }
  return checked;
}

/// Fails if a label (or the title) is clipped, cut by "…", or has a word
/// that stands on more than one line.
void _expectLabelsUnbroken(WidgetTester tester, List<String> labels) {
  for (final label in labels) {
    final finder = paragraphOf(label, within: _table);
    expect(finder, findsOneWidget, reason: 'the label "$label" is shown');
    expectShownInFull(tester, finder);
    expectNotClipped(tester, finder, 'the label "$label"');
    final render = tester.renderObject<RenderParagraph>(finder);
    for (final word in label.split(' ')) {
      expect(
        _linesOf(render, word),
        1,
        reason: 'the word "$word" of "$label" breaks inside the word',
      );
    }
  }
}

Rect _rectOf(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget, reason: 'the text is on screen once');
  return tester.getRect(finder);
}

/// Whether the value stands beside its label, or on a line under it.
enum _Arrangement { sideBySide, stacked }

_Arrangement _arrangementOf(Rect label, Rect value, String what) {
  if (value.top >= label.bottom - 0.5) {
    return _Arrangement.stacked;
  }
  // Beside: both stand at the same height.
  expect(
    value.center.dy,
    inInclusiveRange(label.top, label.bottom),
    reason:
        '$what: the value is neither beside nor under its label '
        '(label $label, value $value)',
  );
  return _Arrangement.sideBySide;
}

/// What a scenario puts on screen.
class _Table {
  const new({required this.rows, this.per100Header, this.labels = const []});

  /// Label and value lines of rows with long values.
  final List<({String label, String eaten, String? per100})> rows;

  /// The header of the per-100 column, or null without the column.
  final String? per100Header;

  /// Labels to check for breaks in a word.
  final List<String> labels;
}

const _allLabels = [
  'Nährwerte',
  'Brennwert',
  'Kohlenhydrate',
  'Ballaststoffe',
  'davon mehrfach ungesättigte Fettsäuren',
];

const _withColumn = _Table(
  per100Header: 'Je 100 g',
  labels: _allLabels,
  rows: [
    (label: 'Brennwert', eaten: '1.849 kJ', per100: '185 kJ'),
    (label: 'Kohlenhydrate', eaten: '497,8 g', per100: '49,78 g'),
    (label: 'Ballaststoffe', eaten: '81 g', per100: '8,1 g'),
    (
      label: 'davon mehrfach ungesättigte Fettsäuren',
      eaten: '35 g',
      per100: '3,5 g',
    ),
  ],
);

const _withoutColumn = _Table(
  labels: ['Nährwerte', 'Brennwert', 'Kohlenhydrate'],
  rows: [
    (label: 'Brennwert', eaten: '1.849 kJ', per100: null),
    (label: 'Kohlenhydrate', eaten: '497,8 g', per100: null),
  ],
);

/// All the checks of K62 for the table on screen.
void _expectTableWhole(
  WidgetTester tester,
  _Table spec, {
  required double scale,
  required double width,
}) {
  expect(_table, findsOneWidget, reason: 'the nutrition table is on screen');
  expect(tester.takeException(), isNull, reason: 'no overflow');
  expect(
    _expectNumbersWhole(tester),
    greaterThan(4),
    reason: 'the table shows numbers with units',
  );
  _expectLabelsUnbroken(tester, spec.labels);
  // The energy cell is "kJ over kcal": its second part stands whole, too.
  expect(_valueOf('442 kcal'), findsOneWidget, reason: 'kcal under the kJ');

  final arrangements = <_Arrangement>{};
  Rect? per100Edge;
  Rect? eatenEdge;
  for (final row in spec.rows) {
    final label = _rectOf(tester, paragraphOf(row.label, within: _table));
    final eaten = _rectOf(tester, _valueOf(row.eaten));
    arrangements.add(_arrangementOf(label, eaten, '"${row.label}" (eaten)'));
    final per100 = row.per100;
    if (per100 != null) {
      final rect = _rectOf(tester, _valueOf(per100));
      arrangements.add(_arrangementOf(label, rect, '"${row.label}" (100 g)'));
      expect(
        rect.right,
        lessThanOrEqualTo(eaten.left + 0.5),
        reason: 'the per-100 value of "${row.label}" is left of the eaten one',
      );
      if (per100Edge != null) {
        expect(
          rect.right,
          closeTo(per100Edge.right, 1),
          reason: 'the per-100 values end at the same place in every row',
        );
      }
      per100Edge = rect;
    }
    if (eatenEdge != null) {
      expect(
        eaten.right,
        closeTo(eatenEdge.right, 1),
        reason: 'the eaten values end at the same place in every row',
      );
    }
    eatenEdge = eaten;
  }
  final header = spec.per100Header;
  if (header != null) {
    final title = _rectOf(tester, paragraphOf('Nährwerte', within: _table));
    final headerRect = _rectOf(tester, _valueOf(header));
    arrangements.add(_arrangementOf(title, headerRect, 'the column header'));
    expect(
      headerRect.right,
      closeTo(per100Edge!.right, 1),
      reason: 'the header "$header" stands over its column',
    );
  }
  expect(
    arrangements.length,
    1,
    reason: 'all rows of the table use the same arrangement: $arrangements',
  );
  if (scale == 1.0) {
    expect(
      arrangements.single,
      _Arrangement.sideBySide,
      reason: 'at text size 1.0 the labels and values stand side by side',
    );
  }
  if (scale == 2.0 && width == 360) {
    expect(
      arrangements.single,
      _Arrangement.stacked,
      reason:
          'at text size 2.0 on a 360 wide phone the labels do not fit '
          'beside the values whole, so each label gets its own line',
    );
  }
}

/// Height, arrangement and the place of the amount ruler at one amount.
({double height, _Arrangement arrangement, double rulerTop}) _shapeOf(
  WidgetTester tester,
) {
  expect(_table, findsOneWidget, reason: 'the nutrition table is on screen');
  final title = _rectOf(tester, paragraphOf('Nährwerte', within: _table));
  final header = _rectOf(tester, _valueOf('Je 100 g'));
  return (
    height: tester.getSize(_table).height,
    arrangement: _arrangementOf(title, header, 'the column header'),
    rulerTop: tester.getTopLeft(find.byKey(EatAmountRuler.fieldKey)).dy,
  );
}

/// The paragraph of the header of the eaten column at 1000 g.
final Finder _eatenHeader1000 = paragraphWhere(
  (words) => RegExp(r'^1\.?000 g$').hasMatch(words),
  within: _table,
  description: 'the eaten header "1.000 g"',
);

/// At text size 1.0 the columns have the widths of today (K62: "stays as
/// today"), the long values of 1000 g in them, and the eaten header ends at
/// the same right edge as the eaten values.
void _expectColumnsAsToday(WidgetTester tester) {
  expect(tester.takeException(), isNull, reason: 'no overflow');
  final per100Header = _rectOf(tester, _valueOf('Je 100 g'));
  expect(
    per100Header.width,
    AppFoodLabel.per100Column,
    reason: 'the per-100 column is as wide as today',
  );
  final eatenHeader = _rectOf(tester, _eatenHeader1000);
  expect(
    eatenHeader.width,
    AppFoodLabel.eatenColumn,
    reason: 'the eaten column is as wide as today',
  );
  for (final row in _withColumn.rows) {
    final per100 = _rectOf(tester, _valueOf(row.per100!));
    expect(
      per100.width,
      AppFoodLabel.per100Column,
      reason: 'the per-100 value of "${row.label}" stands in the usual column',
    );
    expect(per100.right, closeTo(per100Header.right, 0.5));
    final eaten = _rectOf(tester, _valueOf(row.eaten));
    expect(
      eaten.width,
      AppFoodLabel.eatenColumn,
      reason: 'the eaten value of "${row.label}" stands in the usual column',
    );
    expect(
      eaten.right,
      closeTo(eatenHeader.right, 0.5),
      reason:
          'the eaten header ends where the eaten value of "${row.label}" '
          'ends',
    );
  }
}

CalorieEntry _entry({required double grams}) {
  final loggedAt = DateTime(2026, 12, 12, 12);
  return CalorieEntry.create(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Test Haferflocken',
    mealType: MealType.lunch,
    consumedAmount: grams,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: _per100.kcal,
    per100Protein: _per100.protein,
    per100Carbs: _per100.carbs,
    per100Fat: _per100.fat,
    nutrientDetails: const CalorieNutrientDetails(
      per100SaturatedFat: 6.1,
      per100PolyunsaturatedFat: 3.5,
      per100Sugar: 12.34,
      per100Fiber: 8.1,
      per100Salt: 1.2,
    ),
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}

/// The details page after the amount changed to 1000 g.
Future<void> _openChangedDetails(
  WidgetTester tester,
  double scale,
  double width,
) async {
  await openDetailsPage(
    tester,
    scale,
    width: width,
    theme: AppTheme.light(),
    entryOverride: _entry(grams: 200),
  );
  await tester.enterText(find.byKey(EatAmountRuler.fieldKey), '1000');
  await settle(tester);
}

/// The details page of a meal: no per-100 column.
Future<void> _openMealDetails(
  WidgetTester tester,
  double scale,
  double width,
) async {
  final loggedAt = DateTime(2026, 12, 12, 12);
  final meal = CalorieEntry.bundle(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Test Gemüsepfanne',
    mealType: MealType.lunch,
    totalKcal: 442,
    totalProtein: 99,
    totalCarbs: 497.8,
    totalFat: 178.48,
    bundleSourcePreparedMealId: 'meal-1',
    bundleConsumedPortions: 1,
    bundleTotalPortions: 4,
    bundleComponents: const [
      CalorieEntryBundleComponent(
        name: 'Test Nudeln',
        amountLabel: '200 g',
        totalKcal: 442,
        totalProtein: 99,
        totalCarbs: 497.8,
        totalFat: 178.48,
      ),
    ],
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
  await openDetailsPage(
    tester,
    scale,
    width: width,
    theme: AppTheme.light(),
    entryOverride: meal,
  );
}

/// The eat page "Aus Vorrat essen" with 1000 g typed.
Future<void> _openEatPage(
  WidgetTester tester,
  double scale,
  double width,
) async {
  useScreen(tester, scale, width: width);
  final base = pack('long-1', 2000, name: 'Test Haferflocken');
  final item = base.copyWith(
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 44.2,
      per100Fat: 17.848,
      per100SaturatedFat: 6.1,
      per100PolyunsaturatedFat: 3.5,
      per100Carbs: 49.78,
      per100Sugar: 12.34,
      per100Fiber: 8.1,
      per100Protein: 9.9,
      per100Salt: 1.2,
    ),
  );
  await pumpVorrat(tester, items: [item], openItemId: item.id, now: k57Now);
  await openEatPage(tester, grams: 1000);
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in _widths) {
    for (final scale in k57Scales) {
      final where = '(text scale $scale, width ${width.round()})';

      testWidgets('K62: the table on the eat page "Aus Vorrat essen" keeps '
          'numbers with units and labels whole $where', (tester) async {
        await _openEatPage(tester, scale, width);
        _expectTableWhole(tester, _withColumn, scale: scale, width: width);
      });

      testWidgets('K62: the table on the diary entry details page keeps '
          'numbers with units and labels whole after a change of the '
          'amount $where', (tester) async {
        await _openChangedDetails(tester, scale, width);
        _expectTableWhole(tester, _withColumn, scale: scale, width: width);
      });

      testWidgets('K62: the table keeps its height and arrangement while I '
          'change the amount from 5 g to 99 g and 1000 g $where', (
        tester,
      ) async {
        await openDetailsPage(
          tester,
          scale,
          width: width,
          theme: AppTheme.light(),
          entryOverride: _entry(grams: 200),
        );
        final shapes =
            <
              int,
              ({double height, _Arrangement arrangement, double rulerTop})
            >{};
        for (final grams in [5, 99, 1000]) {
          await tester.enterText(find.byKey(EatAmountRuler.fieldKey), '$grams');
          await settle(tester);
          expect(tester.takeException(), isNull, reason: 'no overflow');
          shapes[grams] = _shapeOf(tester);
        }
        final small = shapes[5]!;
        for (final grams in [99, 1000]) {
          final shape = shapes[grams]!;
          expect(
            shape.arrangement,
            small.arrangement,
            reason: 'the arrangement at $grams g is the one at 5 g',
          );
          expect(
            shape.height,
            closeTo(small.height, 0.5),
            reason: 'the table at $grams g is as high as at 5 g',
          );
          expect(
            shape.rulerTop,
            closeTo(small.rulerTop, 0.5),
            reason: 'the ruler does not jump when the amount is $grams g',
          );
        }
      });

      testWidgets('K62: the table of a meal without a per-100 column keeps '
          'numbers with units and labels whole $where', (tester) async {
        await _openMealDetails(tester, scale, width);
        _expectTableWhole(tester, _withoutColumn, scale: scale, width: width);
      });
    }
  }

  for (final width in _widths) {
    testWidgets('K62: at text size 1.0 the columns of the details page keep '
        'their usual widths with the long values, and the eaten header '
        'ends where the eaten values end (width ${width.round()})', (
      tester,
    ) async {
      await _openChangedDetails(tester, 1, width);
      _expectColumnsAsToday(tester);
    });

    testWidgets('K62: at text size 1.0 the columns of the eat page keep '
        'their usual widths with the long values, and the eaten header '
        'ends where the eaten values end (width ${width.round()})', (
      tester,
    ) async {
      await _openEatPage(tester, 1, width);
      _expectColumnsAsToday(tester);
    });
  }
}
