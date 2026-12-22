// M58 with four digits (review finding after the second round of #1015
// step 2): on the meal page at 360 dp the big number "1.020", "/ 1.050 kcal"
// and "+300 geplant" still stand on one text baseline, and the big number is
// painted as large as with 549. Everything is measured where it is painted
// (with the transform of a scaled-down parent), not from the baseline that a
// render box reports for itself.
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_kcal_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart' show expectNotClipped;
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

RenderParagraph _paragraph(WidgetTester tester, Key key) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byKey(key),
        matching: find.byType(RichText),
        matchRoot: true,
      ),
    );

/// The y of the text baseline of [key] where it is painted on the screen.
double _paintedBaseline(WidgetTester tester, Key key) {
  final paragraph = _paragraph(tester, key);
  final distance = paragraph.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  return paragraph.localToGlobal(Offset(0, distance)).dy;
}

/// The painted height of one line of [key]: its height times the scale that
/// its parents give it.
double _paintedHeight(WidgetTester tester, Key key) {
  final paragraph = _paragraph(tester, key);
  final scale = paragraph.getTransformTo(null).entry(1, 1);
  return paragraph.size.height * scale;
}

/// The painted rectangle of [key].
Rect _paintedRect(WidgetTester tester, Key key) {
  final paragraph = _paragraph(tester, key);
  return MatrixUtils.transformRect(
    paragraph.getTransformTo(null),
    Offset.zero & paragraph.size,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required double eaten,
  required double planned,
}) async {
  final harness = await mealDay(
    eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: eaten)],
    planned: [food('p1', 'Skyr', MealType.lunch, kcal: planned)],
    view: FoodListView.bars,
    // 72 % of 1.460 kcal is 1.051: a target of four digits.
    shares: '10,72,10,8',
  );
  await harness.pumpHome(
    tester,
    location: AppRoutes.homeDiaryMealPath('lunch'),
  );
  tester.view.physicalSize = const Size(360 * 2.5, 4000);
  await settle(tester);
  expect(find.byKey(MealPageKeys.page), findsOneWidget, reason: 'setup');
}

/// The app's real font under the name the harness's default theme uses too,
/// so no test asks for one baseline where the wide test font cannot fit it.
Future<void> _loadRealFonts() async {
  await loadAppFonts();
  final loader = FontLoader('Roboto');
  for (final file in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Geist-$file.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// The two examples of the criterion: (eaten, target, planned).
const _examples = [(1020, 1050, 300), (549, 788, 473)];

Future<void> _pumpLine(
  WidgetTester tester, {
  required double width,
  required double scale,
  required (int, int, int) example,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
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
          child: DiaryMealKcalLine(
            eaten: example.$1,
            barPlanned: example.$3,
            openPlanned: example.$3,
            target: example.$2,
          ),
        ),
      ),
    ),
  ),
);

/// What is wrong with the line as pumped, or an empty list.
List<String> _faults(WidgetTester tester, double width, double scale) {
  final faults = <String>[];
  final error = tester.takeException();
  if (error != null) {
    faults.add('threw: ${error.toString().split('\n').first}');
    return faults;
  }
  final line = tester.getRect(find.byKey(MealPageKeys.kcalLine));
  final number = _paintedRect(tester, MealPageKeys.kcalNumber);
  final target = _paintedRect(tester, MealPageKeys.kcalTarget);
  final plan = _paintedRect(tester, MealPageKeys.kcalPlanned);
  for (final (name, key, rect) in [
    ('number', MealPageKeys.kcalNumber, number),
    ('target', MealPageKeys.kcalTarget, target),
    ('plan', MealPageKeys.kcalPlanned, plan),
  ]) {
    final paragraph = _paragraph(tester, key);
    if (paragraph.didExceedMaxLines) faults.add('$name is cut');
    if (rect.left < line.left - 0.5 || rect.right > line.right + 0.5) {
      faults.add('$name $rect runs out of the line $line');
    }
  }
  if (scale == 1) {
    if (_paintedHeight(tester, MealPageKeys.kcalNumber) <
        _paragraph(tester, MealPageKeys.kcalNumber).size.height - 0.5) {
      faults.add('the number is scaled down');
    }
    final targetParagraph = _paragraph(tester, MealPageKeys.kcalTarget);
    final plain = targetParagraph.text.toPlainText();
    final lines = targetParagraph
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: plain.length),
        )
        .map((box) => box.top.round())
        .toSet();
    if (lines.length > 1) {
      faults.add('the target is broken into two lines');
    }
  }
  if ((plan.right - line.right).abs() > 0.5) {
    faults.add(
      'the plan ends at ${plan.right}, not at the line end '
      '${line.right}',
    );
  }
  final numberBaseline = _paintedBaseline(tester, MealPageKeys.kcalNumber);
  final onBaseline =
      (_paintedBaseline(tester, MealPageKeys.kcalPlanned) - numberBaseline)
          .abs() <=
      1;
  final below = plan.top >= number.bottom - 1 && plan.top >= target.bottom - 1;
  if (!onBaseline && !below) {
    faults.add('the plan is neither on the baseline nor below the line');
  }
  if (onBaseline &&
      (_paintedBaseline(tester, MealPageKeys.kcalTarget) - numberBaseline)
              .abs() >
          1 &&
      target.top < number.bottom - 1) {
    faults.add('the target is off the baseline');
  }
  return faults;
}

void main() {
  setUpAll(_loadRealFonts);

  for (final example in _examples) {
    for (final (scale, step) in [(1.0, 1), (1.15, 4), (1.3, 4), (2.0, 4)]) {
      testWidgets('M58: the kcal line ${example.$1} / ${example.$2}, '
          '+${example.$3} at text size $scale over 280 to 400 dp: no '
          'overflow, nothing cut, plan at the right edge, on the baseline '
          'or below', (tester) async {
        final faults = <String>[];
        for (var w = 280; w <= 400; w += step) {
          await _pumpLine(
            tester,
            width: w.toDouble(),
            scale: scale,
            example: example,
          );
          faults.addAll(
            _faults(tester, w.toDouble(), scale).map((f) => 'width $w: $f'),
          );
        }
        expect(faults.length, 0, reason: faults.take(8).join('\n'));
      });
    }

    testWidgets('M58: at text size 1 on 328 dp (a 360 dp phone) '
        '${example.$1} / ${example.$2}, +${example.$3} stand on one '
        'line, one baseline', (tester) async {
      await _pumpLine(tester, width: 328, scale: 1, example: example);

      final number = _paintedBaseline(tester, MealPageKeys.kcalNumber);
      expect(
        _paintedBaseline(tester, MealPageKeys.kcalTarget),
        closeTo(number, 1),
      );
      expect(
        _paintedBaseline(tester, MealPageKeys.kcalPlanned),
        closeTo(number, 1),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('M58: 1.020 eaten, target 1.050, 300 planned, at 360 dp: one '
      'painted baseline, and the big number as large as with 549', (
    tester,
  ) async {
    await _pump(tester, eaten: 549, planned: 300);
    final heightWith549 = _paintedHeight(tester, MealPageKeys.kcalNumber);
    await tester.pumpWidget(const SizedBox.shrink());

    await _pump(tester, eaten: 1020, planned: 300);

    expect(
      tester
          .widget<Text>(find.byKey(MealPageKeys.kcalNumber))
          .data!
          .replaceAll('\u00A0', ' '),
      '1.020',
      reason: 'setup',
    );
    expect(
      tester.widget<Text>(find.byKey(MealPageKeys.kcalTarget)).data,
      startsWith('/ 1.05'),
      reason: 'setup: a target of four digits',
    );
    final number = _paintedBaseline(tester, MealPageKeys.kcalNumber);
    expect(
      _paintedBaseline(tester, MealPageKeys.kcalTarget),
      closeTo(number, 1),
      reason: 'the target stands on the baseline of the big number',
    );
    expect(
      _paintedBaseline(tester, MealPageKeys.kcalPlanned),
      closeTo(number, 1),
      reason: '"+300 geplant" stands on the baseline of the big number',
    );
    expect(
      _paintedHeight(tester, MealPageKeys.kcalNumber),
      closeTo(heightWith549, 0.5),
      reason: 'the big number is painted as large as with 549',
    );
  });

  testWidgets('M58: at text size 1.3 on 360 dp: one painted baseline, or '
      '"+300 geplant" on its own line; nothing cut', (tester) async {
    setTextScale(tester, 1.3);
    await _pump(tester, eaten: 1020, planned: 300);

    final number = _paintedBaseline(tester, MealPageKeys.kcalNumber);
    expect(
      _paintedBaseline(tester, MealPageKeys.kcalTarget),
      closeTo(number, 1),
      reason: 'the target stands on the baseline of the big number',
    );
    final planned = _paintedBaseline(tester, MealPageKeys.kcalPlanned);
    final numberRect = _paintedRect(tester, MealPageKeys.kcalNumber);
    final plannedRect = _paintedRect(tester, MealPageKeys.kcalPlanned);
    expect(
      (planned - number).abs() <= 1 || plannedRect.top >= numberRect.bottom - 1,
      isTrue,
      reason:
          '"+300 geplant" shares the baseline ($planned vs $number) or '
          'stands on its own line below the number',
    );
    for (final key in [
      MealPageKeys.kcalNumber,
      MealPageKeys.kcalTarget,
      MealPageKeys.kcalPlanned,
    ]) {
      expectNotClipped(
        tester,
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(RichText),
          matchRoot: true,
        ),
        '$key at text size 1.3',
      );
      final rect = _paintedRect(tester, key);
      final line = tester.getRect(find.byKey(MealPageKeys.kcalLine));
      expect(rect.left, greaterThanOrEqualTo(line.left - 0.5), reason: '$key');
      expect(rect.right, lessThanOrEqualTo(line.right + 0.5), reason: '$key');
    }
  });
}
