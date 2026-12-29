import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/progress/domain/progress_day.dart';
import 'package:yamt/features/progress/presentation/progress_week_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_bar.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_week_days.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'tiles_harness.dart';
import 'trends_examples.dart';

const String _path = AppRoutes.homeProgressWeek;
final Finder _page = find.byType(ProgressWeekPage);
const String _why =
    'Dein Ziel ist an Trainingstagen höher. Es wächst oder sinkt auch mit '
    'deinem Verbrauch.';

Future<void> _pump(
  WidgetTester tester,
  List<ProgressDay> days, {
  bool isGaining = false,
  DateTime? today,
}) => pumpTiles(
  tester,
  overrides: [weekOverride(days, isGaining: isGaining, today: today)],
);

List<ProgressDetailBar> _bars(WidgetTester tester) => tester
    .widgetList<ProgressDetailBar>(
      find.descendant(
        of: find.byType(ProgressWeekDays),
        matching: find.byType(ProgressDetailBar),
      ),
    )
    .toList();

Color? _numberColor(WidgetTester tester, String words) =>
    firstColor(tester, wordsIn(_page, words));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F11: the week of the example', (tester) async {
    await _pump(tester, weekExample());
    final tile = tileOf(_path);
    expect(wordsIn(tile, '2.256 kcal'), findsOneWidget);
    expect(wordsIn(tile, 'am Tag, Ziel 2.260'), findsOneWidget);

    await openTile(tester, _path);

    for (final words in [
      '5.455 kcal übrig',
      '25. – 31. Dez.',
      'Tag 5 von 7',
      '10.505 von 15.960 kcal gegessen',
      '2.310 von 2.400',
      '2.105 von 2.120',
      '2.420 von 2.400',
      '2.190 von 2.120',
      'Heute',
      '1.480 von 2.400',
      '– von 2.120',
      '– von 2.400',
      _why,
      'Im Schnitt, 4 volle Tage',
      '2.256 von 2.260 kcal',
      '78 g',
      'Ziel 75 g',
      '232 g',
      'Ziel 238 g',
      '156 g',
      'Ziel 158 g',
    ]) {
      expect(wordsIn(_page, words), findsOneWidget, reason: words);
    }
  });

  testWidgets('F11: the first day shows today and no average', (tester) async {
    final today = DateTime(2026, 12, 25);
    await _pump(tester, [
      weekDay(25, 900, 2400, today: today),
      for (var day = 26; day <= 31; day++)
        weekDay(day, null, 2120, today: today),
    ], today: today);
    final tile = tileOf(_path);
    expect(wordsIn(tile, '900 kcal'), findsOneWidget);
    expect(wordsIn(tile, 'heute, Ziel 2.400'), findsOneWidget);

    await openTile(tester, _path);
    expect(find.textContaining('Im Schnitt'), findsNothing);
  });

  testWidgets('F11: more than the week allows is „drüber“', (tester) async {
    await _pump(tester, [
      for (var day = 25; day <= 28; day++) weekDay(day, 3480, 2000),
      weekDay(29, 400, 2000),
      weekDay(30, null, 2000),
      weekDay(31, null, 2000),
    ]);
    await openTile(tester, _path);

    expect(wordsIn(_page, '320 kcal drüber'), findsOneWidget);
    // The same goal on every day needs no explanation.
    expect(find.text(_why), findsNothing);
  });

  testWidgets('F11: a pause day and a day without an entry do not count', (
    tester,
  ) async {
    await _pump(tester, [
      weekDay(25, 2000, 2100),
      weekDay(26, 4000, 2100, isPause: true),
      weekDay(27, null, 2100),
      weekDay(28, 2200, 2100),
      weekDay(29, 1000, 2100),
      weekDay(30, null, 2100),
      weekDay(31, null, 2100),
    ]);
    await openTile(tester, _path);

    expect(wordsIn(_page, 'Pause'), findsOneWidget);
    expect(wordsIn(_page, '– von 2.100'), findsNWidgets(3));
    // Five days count: 10.500 less 5.200.
    expect(wordsIn(_page, '5.300 kcal übrig'), findsOneWidget);
    expect(wordsIn(_page, 'Im Schnitt, 2 volle Tage'), findsOneWidget);
    expect(wordsIn(_page, '2.100 von 2.100 kcal'), findsOneWidget);
  });

  testWidgets('F12: losing shows the part over the goal in orange', (
    tester,
  ) async {
    await _pump(tester, weekExample());
    await openTile(tester, _path);
    final colors = FoodLabelColors.of(tester.element(_page));

    final bars = _bars(tester);
    expect(bars.map((bar) => bar.goalShare).toSet(), hasLength(1));
    expect(bars.map((bar) => bar.hasGoalLine).toSet(), {true});
    expect(bars[1].share, lessThan(bars[1].goalShare!));
    expect(bars[3].share, greaterThan(bars[3].goalShare!));
    expect((bars[3].color, bars[3].overColor), (colors.accent, colors.over));
    expect(_numberColor(tester, '2.190 von 2.120'), colors.over);
    expect(_numberColor(tester, '2.105 von 2.120'), colors.ink);
  });

  testWidgets('F12: gaining warns of a short finished day only', (
    tester,
  ) async {
    await _pump(tester, weekExample(), isGaining: true);
    await openTile(tester, _path);
    final colors = FoodLabelColors.of(tester.element(_page));

    expect(_bars(tester)[3].overColor, isNull);
    expect(_numberColor(tester, '2.190 von 2.120'), colors.ink);
    expect(_numberColor(tester, '2.105 von 2.120'), colors.low);
    expect(_numberColor(tester, '1.480 von 2.400'), colors.ink);
  });

  for (final isGaining in [false, true]) {
    testWidgets('F12: the tile over its goal, gaining: $isGaining', (
      tester,
    ) async {
      await _pump(tester, [
        weekDay(25, 2300, 2000),
        weekDay(29, 0, 2000),
      ], isGaining: isGaining);
      final tile = tileOf(_path);
      final colors = FoodLabelColors.of(tester.element(tile));

      expect(
        firstColor(tester, wordsIn(tile, 'am Tag, Ziel 2.000')),
        isGaining ? colors.muted : colors.over,
      );
    });
  }
}
