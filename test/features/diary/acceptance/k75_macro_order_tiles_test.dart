// K75 of lib/features/diary/CRITERIA.md (#1043): the "Nährwerte" tile, the
// meal page and the preview of the view "Tabelle" name fat, carbs, protein.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_entries_view_preview.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

const _fat = ['F', 'Fett'];
const _carbs = ['K', 'Kohlenh.', 'Kohlenhydrate'];
const _protein = ['E', 'Eiweiß'];

String _plain(Text text) => text.data ?? text.textSpan?.toPlainText() ?? '';

// Left to right in one line, else top to bottom.
int _readingOrder(Rect a, Rect b) => (a.center.dy - b.center.dy).abs() < 4
    ? a.left.compareTo(b.left)
    : a.top.compareTo(b.top);

void main() {
  setUpAll(loadAppFonts);

  for (final (mode, name) in [
    (DiaryTileModes.bars, 'Balken'),
    (DiaryTileModes.rings, 'Ringe'),
    (DiaryTileModes.numbers, 'Zahlen'),
  ]) {
    testWidgets('K75: "Nährwerte" in "$name" names fat, carbs, protein', (
      tester,
    ) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.macros, size: DiaryTileSize.s4x1, mode: mode),
        ],
        hidden: const [
          DiaryTileIds.budget,
          DiaryTileIds.week,
          DiaryTileIds.steps,
          DiaryTileIds.kcal,
          DiaryTileIds.weight,
          DiaryTileIds.entries,
        ],
      );
      await harness.pumpDiary(tester);

      Rect markRect(List<String> mark) {
        final found = find.descendant(
          of: tileSlot(DiaryTileIds.macros),
          matching: find.byWidgetPredicate(
            (w) => w is Text && mark.contains(_plain(w)),
          ),
        );
        expect(found, findsOneWidget, reason: 'mark ${mark.first}');
        return tester.getRect(found);
      }

      final fat = markRect(_fat);
      final carbs = markRect(_carbs);
      final protein = markRect(_protein);
      expect(_readingOrder(fat, carbs), isNegative, reason: 'F before K');
      expect(_readingOrder(carbs, protein), isNegative, reason: 'K before E');
    });
  }

  testWidgets('K75: the meal page tiles stand Fett, Kohlenh., Eiweiß', (
    tester,
  ) async {
    final harness = await mealDay(
      eaten: [
        food(
          'e1',
          'Putenbrust',
          MealType.lunch,
          kcal: 200,
          protein: 30,
          carbs: 40,
          fat: 10,
        ),
      ],
      view: FoodListView.bars,
    );
    await harness.pumpHome(tester);
    await tester.tap(find.byKey(MealBarKeys.heading('lunch')));
    await settle(tester);

    double left(DiaryBudgetMacroKind kind) =>
        tester.getTopLeft(find.byKey(MealPageKeys.macroTile(kind))).dx;
    expect(
      left(DiaryBudgetMacroKind.fat),
      lessThan(left(DiaryBudgetMacroKind.carbs)),
    );
    expect(
      left(DiaryBudgetMacroKind.carbs),
      lessThan(left(DiaryBudgetMacroKind.protein)),
    );
  });

  testWidgets(
    'K75: the dots of the "Tabelle" preview are fat, carbs, protein',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: SizedBox(
              width: 120,
              height: 80,
              child: DiaryEntriesViewPreview(view: DiaryTileModes.table),
            ),
          ),
        ),
      );
      final accents = MetricAccentColors.of(
        tester.element(find.byType(DiaryEntriesViewPreview)),
      );
      final macroColors = [accents.fat, accents.carbs, accents.protein];
      final dots = <(Rect, Color)>[];
      for (final element
          in find
              .descendant(
                of: find.byType(DiaryEntriesViewPreview),
                matching: find.byType(DecoratedBox),
              )
              .evaluate()) {
        final color =
            ((element.widget as DecoratedBox).decoration as BoxDecoration)
                .color;
        if (color != null && macroColors.contains(color)) {
          dots.add((tester.getRect(find.byWidget(element.widget)), color));
        }
      }
      dots.sort((a, b) => _readingOrder(a.$1, b.$1));

      expect(dots, isNotEmpty);
      expect([for (final dot in dots.take(3)) dot.$2], macroColors);
    },
  );
}
