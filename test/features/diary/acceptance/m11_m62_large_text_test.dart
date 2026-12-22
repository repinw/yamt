// Phone test 3 of #1015 (2026-12-22), the findings at large text, in the
// app's real font: M11 and M32 (the number in the bar keeps the order a to d
// and no border ever runs through it) and M62 (the switch of the meal page
// keeps 4 dp to its outline as drawn). K59, an amount wider than the row,
// is covered by the tests "a long amount at 360 dp" and "a one-line name
// with an amount wider than the row" in
// test/features/diary/presentation/widgets/diary_meal_group/
// diary_food_row_text_test.dart.
import 'dart:math' as math;
import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_plans_switch.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

Rect _paintedText(RenderParagraph paragraph, {bool tight = false}) {
  final plain = paragraph.text.toPlainText();
  final toGlobal = paragraph.getTransformTo(null);
  Rect? rect;
  for (final box in paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: plain.length),
    boxHeightStyle: tight ? BoxHeightStyle.tight : BoxHeightStyle.max,
  )) {
    final one = MatrixUtils.transformRect(toGlobal, box.toRect());
    rect = rect == null ? one : rect.expandToInclude(one);
  }
  return rect!;
}

RenderParagraph _paragraphIn(WidgetTester tester, Finder scope) =>
    tester.renderObject<RenderParagraph>(
      find
          .descendant(
            of: scope,
            matching: find.byType(RichText),
            matchRoot: true,
          )
          .first,
    );

// ---------------------------------------------------------------- the bar

final _bar = DiaryMealKcalBarKeys.ofMeal(MealType.lunch);

Future<void> _pumpBar(
  WidgetTester tester, {
  required double width,
  required double scale,
  required int eaten,
  required int planned,
  required int target,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('de'),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: app!,
    ),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: DiaryMealKcalBar(
            keys: _bar,
            eaten: eaten,
            planned: planned,
            target: target,
            format: NumberFormat.decimalPattern('de').format,
          ),
        ),
      ),
    ),
  ),
);

Rect? _part(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  if (finder.evaluate().isEmpty) return null;
  final rect = tester.getRect(finder.first);
  return rect.width < 0.5 ? null : rect;
}

/// What is wrong with the number of the bar as pumped, or an empty list.
/// [height100] is the painted height of the number at text size 100 %.
List<String> _barFaults(
  WidgetTester tester,
  double height100,
  double width100,
) {
  final faults = <String>[];
  final error = tester.takeException();
  if (error != null) {
    return ['threw: ${error.toString().split('\n').first}'];
  }
  final bar = tester.getRect(find.byKey(_bar.bar));
  final number = _paintedText(
    _paragraphIn(tester, find.byKey(_bar.number!)),
    tight: true,
  );
  if (number.left < bar.left - 0.5 || number.right > bar.right + 0.5) {
    faults.add('the number $number runs out of the bar $bar');
  }
  final parts = {
    'eaten': _part(tester, _bar.eaten),
    'planned': _part(tester, _bar.planned),
    'over': _part(tester, _bar.over),
  }..removeWhere((_, rect) => rect == null);
  var lastRight = bar.left;
  for (final MapEntry(key: name, value: rect) in parts.entries) {
    final part = rect!;
    lastRight = math.max(lastRight, part.right);
    final overlaps =
        number.right > part.left + 0.5 && number.left < part.right - 0.5;
    final inside =
        number.left >= part.left - 0.5 && number.right <= part.right + 0.5;
    if (overlaps && !inside) {
      faults.add('the number $number runs over the border of $name $part');
    }
  }
  final overlapsAny = parts.values.any(
    (part) => number.right > part!.left + 0.5 && number.left < part.right - 0.5,
  );
  if (!overlapsAny && parts.isNotEmpty && number.left < lastRight - 0.5) {
    faults.add('the number $number stands in a gap between parts');
  }
  // Steps a and b: where the number fits the green part at its 100 % size
  // it stands there, and not smaller than that.
  final green = parts['eaten'];
  if (green != null && green.width >= width100 + 20 - 0.5) {
    final inGreen =
        number.left >= green.left - 0.5 && number.right <= green.right + 0.5;
    if (!inGreen) {
      faults.add(
        'the number $number fits the green part $green at its 100 % size '
        '($width100 dp), yet it stands elsewhere',
      );
    } else if (number.height < height100 - 0.3) {
      faults.add(
        'the number in the green part is smaller (${number.height}) than at '
        '100 % ($height100)',
      );
    }
  }
  // Step b: in the green part it is shrunk only down to its 100 % size, and
  // below that only as step d, in the widest part of the bar.
  final eaten = parts['eaten'];
  if (eaten != null &&
      number.left >= eaten.left - 0.5 &&
      number.right <= eaten.right + 0.5 &&
      number.height < height100 - 0.3) {
    final widest = [
      ...parts.values.map((r) => r!.width),
      bar.right - lastRight,
    ].reduce(math.max);
    if (eaten.width < widest - 0.5) {
      faults.add(
        'the number in the green part is smaller (${number.height}) than at '
        '100 % ($height100) though a wider part exists',
      );
    }
  }
  return faults;
}

/// The painted width of the number of a bar at text size 100 %.
Future<double> _numberWidth100(
  WidgetTester tester, {
  required double width,
  required int eaten,
  required int planned,
  required int target,
}) async {
  await _pumpBar(
    tester,
    width: width,
    scale: 1,
    eaten: eaten,
    planned: planned,
    target: target,
  );
  return _paintedText(
    _paragraphIn(tester, find.byKey(_bar.number!)),
    tight: true,
  ).width;
}

double? _height100;

Future<double> _numberHeight100(WidgetTester tester) async {
  if (_height100 != null) return _height100!;
  await _pumpBar(
    tester,
    width: 316,
    scale: 1,
    eaten: 400,
    planned: 0,
    target: 669,
  );
  return _height100 = _paintedText(
    _paragraphIn(tester, find.byKey(_bar.number!)),
    tight: true,
  ).height;
}

/// Non-linear text scaling as on Android 14 and later: small font sizes grow
/// more than large ones (2.0 up to 12 sp, 1.2 from 24 sp, in between
/// linear).
class _NonLinearScaler extends TextScaler {
  const new();

  static double _factor(double fontSize) {
    if (fontSize <= 12) return 2;
    if (fontSize >= 24) return 1.2;
    return 2 + (fontSize - 12) * (1.2 - 2) / 12;
  }

  @override
  double scale(double fontSize) => fontSize * _factor(fontSize);

  @override
  double get textScaleFactor => _factor(14);

  @override
  bool operator ==(Object other) => other is _NonLinearScaler;

  @override
  int get hashCode => 7;
}

void main() {
  setUpAll(loadRealFonts);

  group('M11 and M32: the number of the bar at large text', () {
    const cases = [
      (400, 700, 669, '400 eaten + 700 planned, target 669'),
      (562, 0, 223, '562 eaten, target 223'),
      (1195, 0, 780, '1.195 eaten, target 780'),
      (15, 300, 730, '15 eaten + 300 planned, target 730'),
    ];
    for (final (eaten, planned, target, label) in cases) {
      for (final scale in [1.3, 1.6, 2.0]) {
        testWidgets('M11: $label at text size $scale: no border through the '
            'number (a to d)', (tester) async {
          final height100 = await _numberHeight100(tester);
          final faults = <String>[];
          for (final width in [296.0, 316.0, 340.0]) {
            final width100 = await _numberWidth100(
              tester,
              width: width,
              eaten: eaten,
              planned: planned,
              target: target,
            );
            await _pumpBar(
              tester,
              width: width,
              scale: scale,
              eaten: eaten,
              planned: planned,
              target: target,
            );
            faults.addAll(
              _barFaults(
                tester,
                height100,
                width100,
              ).map((f) => 'width $width: $f'),
            );
          }
          expect(faults, isEmpty, reason: faults.join('\n'));
        });
      }
    }

    for (final scale in [1.3, 1.6, 2.0]) {
      testWidgets('M11: sweep over eaten 0 to 1.500, with and without '
          'plans, text size $scale, bars 296, 316 and 340 dp: no border '
          'through the number', (tester) async {
        final height100 = await _numberHeight100(tester);
        final faults = <String>[];
        for (final target in [223, 669]) {
          for (final planned in [0, 300, 700]) {
            for (var eaten = 0; eaten <= 1500; eaten += 50) {
              for (final width in [296.0, 316.0, 340.0]) {
                final width100 = await _numberWidth100(
                  tester,
                  width: width,
                  eaten: eaten,
                  planned: planned,
                  target: target,
                );
                await _pumpBar(
                  tester,
                  width: width,
                  scale: scale,
                  eaten: eaten,
                  planned: planned,
                  target: target,
                );
                faults.addAll(
                  _barFaults(
                    tester,
                    height100,
                    width100,
                  ).map((f) => '$eaten + $planned / $target at $width: $f'),
                );
              }
            }
          }
        }
        expect(
          faults.length,
          0,
          reason:
              '${faults.length} faults, the first:\n'
              '${faults.take(6).join('\n')}',
        );
      });
    }
  });

  // -------------------------------------------------------------- the switch

  group('M62: the switch keeps 4 dp to its outline as drawn', () {
    /// The shortest distance from [point], inside the stadium [outline], to
    /// its border (the round ends included).
    double inside(Offset point, Rect outline) {
      final radius = outline.height / 2;
      final leftCentre = Offset(outline.left + radius, outline.center.dy);
      final rightCentre = Offset(outline.right - radius, outline.center.dy);
      if (point.dx < leftCentre.dx) {
        return radius - (point - leftCentre).distance;
      }
      if (point.dx > rightCentre.dx) {
        return radius - (point - rightCentre).distance;
      }
      return math.min(point.dy - outline.top, outline.bottom - point.dy);
    }

    double nearest(Rect box, Rect outline) {
      final points = [
        box.topLeft,
        box.topRight,
        box.bottomLeft,
        box.bottomRight,
        box.centerLeft,
        box.centerRight,
        box.topCenter,
        box.bottomCenter,
      ];
      return points.map((p) => inside(p, outline)).reduce(math.min);
    }

    Future<void> pumpSwitch(
      WidgetTester tester, {
      required double width,
      required TextScaler scaler,
      required bool withPlanned,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scaler),
          child: app!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width - 32,
              child: DiaryMealPlansSwitch(
                withPlanned: withPlanned,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    for (final width in [360.0, 384.0, 411.0]) {
      testWidgets('M62: ${width.toInt()} dp with non-linear text scaling '
          '(Android 14): the label is never larger than the page sets it '
          'and never smaller than at 100 %, and keeps 4 dp to the outline', (
        tester,
      ) async {
        const scaler = _NonLinearScaler();
        final faults = <String>[];
        for (final withPlanned in [false, true]) {
          await pumpSwitch(
            tester,
            width: width,
            scaler: TextScaler.noScaling,
            withPlanned: withPlanned,
          );
          final height100 = {
            for (final half in [
              MealPageKeys.switchEaten,
              MealPageKeys.switchWithPlanned,
            ])
              half: _paintedText(
                _paragraphIn(tester, find.byKey(half)),
                tight: true,
              ).height,
          };
          await pumpSwitch(
            tester,
            width: width,
            scaler: scaler,
            withPlanned: withPlanned,
          );
          final outline = tester.getRect(
            find.byKey(MealPageKeys.switchControl),
          );
          // The font size of the labels is 14 sp: what the page would set.
          final pageRatio = scaler.scale(14) / 14;
          for (final half in [
            MealPageKeys.switchEaten,
            MealPageKeys.switchWithPlanned,
          ]) {
            final label = _paintedText(
              _paragraphIn(tester, find.byKey(half)),
              tight: true,
            );
            if (label.height > height100[half]! * pageRatio + 0.5) {
              faults.add(
                '$half: ${label.height} is larger than the page sets it '
                '(${height100[half]! * pageRatio})',
              );
            }
            if (label.height < height100[half]! - 0.3) {
              faults.add(
                '$half: ${label.height} is smaller than at 100 % '
                '(${height100[half]})',
              );
            }
            final gap = nearest(label, outline);
            if (gap < 3.9) {
              faults.add('$half: ${gap.toStringAsFixed(1)} dp to the outline');
            }
          }
          final mark = find.byKey(MealPageKeys.switchSelected);
          if (mark.evaluate().isNotEmpty) {
            final gap = nearest(tester.getRect(mark), outline);
            if (gap < 3.9) {
              faults.add(
                'the check mark is ${gap.toStringAsFixed(1)} dp '
                'from the outline',
              );
            }
          }
          expect(tester.takeException(), isNull);
        }
        expect(faults, isEmpty, reason: faults.join('\n'));
      });
    }

    for (final width in [360.0, 384.0, 411.0]) {
      testWidgets('M62: ${width.toInt()} dp at 100 %, 130 %, 160 % and 200 '
          '%, both halves chosen in turn: every painted letter and the check '
          'mark 4 dp from the outline, no label smaller than at 100 %', (
        tester,
      ) async {
        final harness = await mealDay(
          eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
          planned: [food('p1', 'Skyr', MealType.lunch, kcal: 100)],
          view: FoodListView.bars,
        );
        await harness.pumpHome(
          tester,
          location: AppRoutes.homeDiaryMealPath('lunch'),
        );
        tester.view.physicalSize = Size(width * 2.5, 4000);
        await settle(tester);

        final faults = <String>[];
        final height100 = <(Key, Key), double>{};
        for (final scale in [1.0, 1.3, 1.6, 2.0]) {
          setTextScale(tester, scale);
          for (final pick in [
            MealPageKeys.switchEaten,
            MealPageKeys.switchWithPlanned,
          ]) {
            await tester.tap(find.byKey(pick));
            await settle(tester);
            final outline = tester.getRect(
              find.byKey(MealPageKeys.switchControl),
            );
            for (final half in [
              MealPageKeys.switchEaten,
              MealPageKeys.switchWithPlanned,
            ]) {
              final label = _paintedText(
                _paragraphIn(tester, find.byKey(half)),
                tight: true,
              );
              final gap = nearest(label, outline);
              if (gap < 3.9) {
                faults.add(
                  'size $scale, $pick chosen: the letters of $half are '
                  '${gap.toStringAsFixed(1)} dp from the outline',
                );
              }
              final paragraph = _paragraphIn(tester, find.byKey(half));
              final plain = paragraph.text.toPlainText();
              final lines = <String>[];
              double? lineTop;
              for (var i = 0; i < plain.length; i += 1) {
                final boxes = paragraph.getBoxesForSelection(
                  TextSelection(baseOffset: i, extentOffset: i + 1),
                );
                if (boxes.isEmpty) continue;
                if (lineTop == null || (boxes.first.top - lineTop).abs() > 2) {
                  lineTop = boxes.first.top;
                  lines.add('');
                }
                lines.last += plain[i];
              }
              lines.replaceRange(0, lines.length, lines.map((l) => l.trim()));
              if (lines.join(' ').replaceAll(RegExp(r'\s+'), ' ') !=
                  plain.replaceAll(RegExp(r'\s+'), ' ')) {
                faults.add(
                  'size $scale, $pick chosen: the label of $half breaks '
                  'inside a word: $lines',
                );
              }
              if (scale == 1.0) height100[(half, pick)] = label.height;
              if (scale > 1 && label.height < height100[(half, pick)]! - 0.3) {
                faults.add(
                  'size $scale, $pick chosen: the label of $half is smaller '
                  'than at 100 %',
                );
              }
            }
            final mark = find.descendant(
              of: find.byKey(pick),
              matching: find.byKey(MealPageKeys.switchSelected),
            );
            if (mark.evaluate().isNotEmpty) {
              final gap = nearest(tester.getRect(mark.first), outline);
              if (gap < 3.9) {
                faults.add(
                  'size $scale, $pick chosen: the check mark is '
                  '${gap.toStringAsFixed(1)} dp from the outline',
                );
              }
            }
          }
        }
        expect(faults, isEmpty, reason: faults.take(8).join('\n'));
      });
    }
  });
}
