// B16 to B21 of lib/features/diary/CRITERIA.md (#1061): the colours of the
// macros, the words over the kcal bar, the training and pause buttons (the
// pressed one with its word), no question mark, and the orange plus. The exact
// tones are "Phone only".
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/widgets/app_switch_list_tile.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_line.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_macro_column.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

const DiaryBudgetMacroKind _protein = DiaryBudgetMacroKind.protein;
const DiaryBudgetMacroKind _carbs = DiaryBudgetMacroKind.carbs;
const DiaryBudgetMacroKind _fat = DiaryBudgetMacroKind.fat;

/// The day of B16: 38 of 153, 104 of 260 and [fat] of 72 g.
Future<BuildContext> _pumpMacros(
  WidgetTester tester, {
  double fat = 36,
  DiaryDayStatus status = DiaryDayStatus.today,
  bool isPauseDay = false,
  bool overIsMiss = true,
  bool showEaten = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: Scaffold(
        body: SizedBox(
          width: 200,
          child: DiaryBudgetMacroColumn(
            data: DiaryBudgetCardData(
              day: runDay(3),
              status: status,
              metrics: const DiaryDailyBalanceMetrics(
                bufferAdjustmentKcal: 0,
                realEatenKcal: 1000,
                eatenKcal: 1000,
                realDayLeftKcal: 1000,
                dayLeftKcal: 1000,
                targetKcal: 2000,
              ),
              isPauseDay: isPauseDay,
              overIsMiss: overIsMiss,
              macros: [
                (kind: _protein, eaten: 38, planned: 0, target: 153),
                (kind: _carbs, eaten: 104, planned: 0, target: 260),
                (kind: _fat, eaten: fat, planned: 0, target: 72),
              ],
            ),
            showDetails: false,
            showEaten: showEaten,
            numberFormat: NumberFormat.decimalPattern('de'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.element(find.byType(DiaryBudgetMacroColumn));
}

(String, Color?) _number(WidgetTester tester, DiaryBudgetMacroKind kind) {
  final value = find.byKey(DiaryBudgetCardKeys.macroValue(kind));
  return (textUnder(tester, value), textColorOf(tester, value));
}

Color? _bar(WidgetTester tester, DiaryBudgetMacroKind kind) =>
    fillColorOf(tester, find.byKey(BudgetCardKeys.macroBarEaten(kind)));

final DateTime _today = runDay(3);

DiaryAcceptanceHarness _account({
  double eaten = 1198,
  CalorieGoalMode goal = CalorieGoalMode.lose,
  Set<DateTime> pauseDays = const {},
}) => DiaryAcceptanceHarness(
  now: morningOf(_today),
  goalKcal: 2098,
  goalMode: goal,
  eaten: {_today: eaten},
  pauseDays: pauseDays,
);

final Finder _now = find.byKey(DiaryBudgetCardKeys.nowWord);
final Finder _goal = find.byKey(DiaryBudgetCardKeys.goalWord);

Finder _dayType(DiaryDayType type) =>
    find.byKey(DiaryBudgetCardKeys.dayTypeButton(type));

void main() {
  setUpAll(loadAppFonts);

  group('B16', () {
    testWidgets(
      'B6, B16: all bars in their colour, names grey, only the number '
      'of the lowest macro coloured',
      (tester) async {
        final context = await _pumpMacros(tester);
        final macros = MetricAccentColors.of(context);
        final colors = FoodLabelColors.of(context);

        expect(_bar(tester, _protein), macros.protein);
        expect(_bar(tester, _carbs), macros.carbs);
        expect(_bar(tester, _fat), macros.fat);
        final (protein, proteinColor) = _number(tester, _protein);
        expect(protein, '115 g');
        expect(proteinColor, isNot(colors.ink));
        expect(
          HSLColor.fromColor(proteinColor!).hue,
          closeTo(HSLColor.fromColor(macros.protein).hue, 8),
        );
        expect(_number(tester, _carbs), ('156 g', colors.ink));
        expect(_number(tester, _fat), ('36 g', colors.ink));
        for (final name in ['Eiweiß', 'Kohlenh.', 'Fett']) {
          expect(textColorOf(tester, find.text(name)), colors.muted);
        }
      },
    );

    testWidgets('B16: a past day has coloured bars and no coloured number', (
      tester,
    ) async {
      final context = await _pumpMacros(tester, status: DiaryDayStatus.past);

      expect(_bar(tester, _fat), MetricAccentColors.of(context).fat);
      for (final kind in DiaryBudgetMacroKind.values) {
        expect(_number(tester, kind).$2, FoodLabelColors.of(context).ink);
      }
    });

    testWidgets('B16: a pause day is grey', (tester) async {
      final context = await _pumpMacros(tester, isPauseDay: true);

      for (final kind in DiaryBudgetMacroKind.values) {
        expect(_bar(tester, kind), FoodLabelColors.of(context).muted);
        expect(_number(tester, kind).$2, FoodLabelColors.of(context).muted);
      }
    });
  });

  testWidgets('B17: the menu "Tagesbudget" has no switch "Nährwerte immer '
      'bunt", and a phone that had it on shows one coloured number', (
    tester,
  ) async {
    final account = _account();
    await account.preferences.setString('app_all_macros_colored_v1', '1');
    await account.pumpDiary(tester);
    final colors = FoodLabelColors.of(
      tester.element(find.byKey(DiaryBudgetCardKeys.card)),
    );

    // The entry splits its kcal 25/50/25, so at most one macro is lowest.
    expect(
      DiaryBudgetMacroKind.values.where(
        (kind) => _number(tester, kind).$2 != colors.ink,
      ),
      hasLength(1),
    );
    await openSollStrichMenu(tester);
    expect(find.byType(AppSwitchListTile), findsWidgets);
    expect(find.textContaining('immer bunt'), findsNothing);
  });

  group('B18', () {
    testWidgets('B18: the words show only with the details open, over their '
        'marks', (tester) async {
      await _account().pumpDiary(tester);
      expect(_now, findsNothing);
      expect(_goal, findsNothing);

      await toggleDetails(tester);

      expect(textUnder(tester, _now), 'jetzt');
      expect(textUnder(tester, _goal), 'Ziel');
      final bar = globalRect(tester, find.byKey(BudgetCardKeys.kcalBar));
      final goal = globalRect(tester, _goal);
      expect(goal.bottom, lessThanOrEqualTo(bar.top + 0.5));
      expect(goal.center.dx, closeTo(bar.left + bar.width / 1.2, 1.5));
      expect(globalRect(tester, _now).right, lessThan(goal.left));
      final arrow = globalRect(
        tester,
        find.descendant(
          of: find.byKey(DiaryBudgetCardKeys.kcalColumn),
          matching: find.byKey(DiaryBudgetLine.paceKey),
        ),
      );
      expect(globalRect(tester, _now).center.dx, closeTo(arrow.center.dx, 1.5));
    });

    testWidgets('B18: without "Soll-Strich" and on another day only "Ziel"', (
      tester,
    ) async {
      final account = _account();
      await account.pumpDiary(tester);
      await toggleDetails(tester);
      await nextDay(tester);
      expect(_now, findsNothing);
      expect(_goal, findsOneWidget);
      await previousDay(tester);
      expect(_now, findsOneWidget);

      await setSollStrich(tester, on: false);
      expect(_now, findsNothing);
      expect(_goal, findsOneWidget);
    });

    testWidgets('B18: a pause day has no words', (tester) async {
      await _account(pauseDays: {_today}).pumpDiary(tester);
      await toggleDetails(tester);

      expect(_now, findsNothing);
      expect(_goal, findsNothing);
    });

    testWidgets('B18: late in the day and at every text size the words '
        'neither touch nor leave the column', (tester) async {
      final account = DiaryAcceptanceHarness(
        now: _today.add(const Duration(hours: 23)),
        goalKcal: 2098,
        eaten: {_today: 1198},
      );
      await account.pumpDiary(tester);
      tester.view.physicalSize = const Size(360 * 2.5, 6000);
      await settle(tester);
      await toggleDetails(tester);
      for (final scale in [1.0, 1.3, 2.0, 3.0]) {
        setTextScale(tester, scale);
        await settle(tester);

        final bar = globalRect(tester, find.byKey(BudgetCardKeys.kcalBar));
        final now = globalRect(tester, _now);
        final goal = globalRect(tester, _goal);
        expect(now.right, lessThan(goal.left), reason: 'size $scale');
        expect(now.left, greaterThanOrEqualTo(bar.left - 0.5));
        expect(goal.right, lessThanOrEqualTo(bar.right + 0.5));
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('B19', () {
    testWidgets('B19: only the pressed button names itself; a tap sets the '
        'type, a second tap makes the day normal again', (tester) async {
      await _account().pumpDiary(tester);
      final colors = FoodLabelColors.of(
        tester.element(_dayType(DiaryDayType.training)),
      );
      Color? fill(DiaryDayType type) =>
          (tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: _dayType(type),
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .decoration
                  as ShapeDecoration)
              .color;
      void expectPressed(DiaryDayType? pressed) {
        for (final (type, sign, name, word) in [
          (
            DiaryDayType.training,
            Icons.fitness_center_rounded,
            'Trainingstag',
            'Training',
          ),
          (DiaryDayType.pause, Icons.pause_rounded, 'Pausentag', 'Pause'),
        ]) {
          final button = _dayType(type);
          expect(
            find.descendant(of: button, matching: find.byIcon(sign)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: button, matching: find.text(word)),
            type == pressed ? findsOneWidget : findsNothing,
            reason: 'the word on ${type.name}',
          );
          expect(fill(type), type == pressed ? colors.ink : colors.paper);
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  widget.properties.label == name &&
                  widget.properties.button == true &&
                  widget.properties.selected == (type == pressed),
            ),
            findsOneWidget,
          );
        }
      }

      expectPressed(null);
      for (final type in [DiaryDayType.training, DiaryDayType.pause]) {
        await tester.tap(_dayType(type));
        await settle(tester);
        expectPressed(type);

        await tester.tap(_dayType(type));
        await settle(tester);
        expectPressed(null);
      }
    });
  });

  group('B20', () {
    testWidgets('B20: with the details closed and open there is no question '
        'mark', (tester) async {
      await _account().pumpDiary(tester);
      for (var i = 0; i < 2; i += 1) {
        expect(find.byIcon(Icons.question_mark_rounded), findsNothing);
        expect(find.bySemanticsLabel('Was bedeutet das?'), findsNothing);
        await toggleDetails(tester);
      }
    });
  });

  group('B21', () {
    testWidgets('B21: 96 of 72 g reads "+24 g" in orange, and so is its part '
        'of the bar', (tester) async {
      await _pumpMacros(tester, fat: 96);

      final (text, color) = _number(tester, _fat);
      expect(text, '+24 g');
      expect(isOrange(color), isTrue);
      expect(
        isOrange(
          fillColorOf(tester, find.byKey(BudgetCardKeys.macroBarOver(_fat))),
        ),
        isTrue,
      );
    });

    testWidgets('B21: with "Zunehmen" "+24 g" and its part of the bar are in '
        'the text colour', (tester) async {
      final context = await _pumpMacros(tester, fat: 96, overIsMiss: false);
      final ink = FoodLabelColors.of(context).ink;

      expect(_number(tester, _fat), ('+24 g', ink));
      expect(
        fillColorOf(tester, find.byKey(BudgetCardKeys.macroBarOver(_fat))),
        ink,
      );
    });

    for (final (before, goal, orange) in [
      (CalorieGoalMode.gain, CalorieGoalMode.gain, false),
      (CalorieGoalMode.lose, CalorieGoalMode.lose, true),
      (CalorieGoalMode.lose, CalorieGoalMode.gain, false),
      (CalorieGoalMode.gain, CalorieGoalMode.lose, true),
    ]) {
      testWidgets('B21, M71: on a practice day, before the goal counts, a plus '
          'is ${orange ? '' : 'not '}orange with "${goal.name}" after '
          '"${before.name}"', (tester) async {
        final account = DiaryAcceptanceHarness(
          now: morningOf(_today),
          goalMode: before,
          goalChange: GoalChange(
            goalMode: goal,
            setOn: _today,
            countsFrom: runDay(5),
            kcal: 2000,
          ),
          eaten: {_today: 6000},
        );
        await saveLayout(
          account,
          tiles: [
            place(DiaryTileIds.budget),
            place(DiaryTileIds.entries, mode: FoodListView.bars.id),
          ],
        );
        await account.pumpDiary(tester);

        for (final kind in DiaryBudgetMacroKind.values) {
          final (text, color) = _number(tester, kind);
          expect(text, startsWith('+'));
          expect(isOrange(color), orange, reason: text);
        }
        final kcal = find.byKey(DiaryBudgetCardKeys.kcalValue);
        expect(textUnder(tester, kcal), startsWith('+'));
        expect(isOrange(textColorOf(tester, kcal)), orange);
        final parts = [
          for (final meal in MealType.values)
            find.byKey(MealBarKeys.barOver(meal.name)),
        ].where((part) => part.evaluate().isNotEmpty);
        expect(parts, isNotEmpty);
        for (final part in parts) {
          expect(isOrange(fillColorOf(tester, part)), orange);
        }
      });
    }

    testWidgets('B21: in "Gegessen" "96 g" has no plus and is not orange', (
      tester,
    ) async {
      final context = await _pumpMacros(tester, fat: 96, showEaten: true);

      expect(_number(tester, _fat), ('96 g', FoodLabelColors.of(context).ink));
    });
  });
}
