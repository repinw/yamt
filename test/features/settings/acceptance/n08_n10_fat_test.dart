// N8, N9 and N10 of lib/features/settings/CRITERIA.md (#1064): the g/kg
// beside the grams, the fat thumb, and the one line that says when and why
// we adjusted fat. The profile is 80 kg at 180 cm, so the counting weight
// is 80 kg; the expected numbers are those of the criteria's tables.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet_keys.dart';

import 'macro_goals_harness.dart';

const Key _fatSlider = SettingsMacroGoalsSheetKeys.fatSlider;
const Key _proteinSlider = SettingsMacroGoalsSheetKeys.proteinSlider;

/// Protein set 2,5 g/kg (200 g), fat automatic.
const _proteinSet = <String, dynamic>{'custom_protein_multiplier': 2.5};

/// Protein set 2,5 g/kg (200 g) and fat set 0,8 g/kg (64 g).
const _bothSet = <String, dynamic>{
  'custom_protein_multiplier': 2.5,
  'custom_fat_multiplier': 0.8,
};

double _perKg(WidgetTester tester, Key slider) =>
    double.parse(gramsPerKgText(tester, slider).replaceAll(',', '.'));

const _lowerDe = 'Wir senken Fett, damit genug Kohlenhydrate bleiben.';
const _raiseDe =
    'Wir erhöhen Fett, weil Kohlenhydrate höchstens 40 % ausmachen.';
const _lowerEn = 'We lower fat so that enough carbs remain.';
const _raiseEn = 'We raise fat because carbs make up at most 40%.';

/// The texts of the sheet that are one of the two lines of N10.
List<String> _lines(WidgetTester tester, {bool english = false}) =>
    sheetTexts(tester, title: english ? 'Macro Distribution' : sheetTitleDe)
        .where(
          (t) => english
              ? t == _lowerEn || t == _raiseEn
              : t == _lowerDe || t == _raiseDe,
        )
        .toList();

void main() {
  group('N8', () {
    testWidgets('N8: 64 g fat at 80 kg read 0,8 g/kg', (tester) async {
      await openSheetFor(tester, goalKcal: 2000, seed: _bothSet);

      expect(gramsBesideSlider(tester, _fatSlider), 64);
      expect(_perKg(tester, _fatSlider), 0.8);
    });

    testWidgets('N8: 56 g fat at 80 kg read 0,7 g/kg', (tester) async {
      await openSheetFor(tester, goalKcal: 1700, seed: _bothSet);

      expect(readPreview(tester).macros[Macro.fat]!.grams, 56);
      expect(gramsBesideSlider(tester, _fatSlider), 56);
      expect(_perKg(tester, _fatSlider), 0.7);
    });

    testWidgets('N8: 111 g fat at 80 kg read 1,4 g/kg', (tester) async {
      await openSheetFor(tester, goalKcal: 3000, seed: _bothSet);

      expect(readPreview(tester).macros[Macro.fat]!.grams, 111);
      expect(gramsBesideSlider(tester, _fatSlider), 111);
      expect(_perKg(tester, _fatSlider), 1.4);
    });

    testWidgets('N8: 168 g protein at 80 kg read 2,1 g/kg', (tester) async {
      await openSheetFor(
        tester,
        goalKcal: 2480,
        seed: {'custom_protein_multiplier': 2.1, 'custom_fat_multiplier': 0.8},
      );

      expect(gramsBesideSlider(tester, _proteinSlider), 168);
      expect(_perKg(tester, _proteinSlider), 2.1);
    });
  });

  group('N9', () {
    testWidgets('N9: automatic fat, base goal 1.700: the thumb moves to 0,7 '
        'beside 56 g', (tester) async {
      await openSheetFor(tester, goalKcal: 1700, seed: _proteinSet);

      expect(gramsBesideSlider(tester, _fatSlider), 56);
      expect(_perKg(tester, _fatSlider), 0.7);
      expect(fatThumb(tester), closeTo(0.7, 0.01));
    });

    testWidgets('N9: automatic fat, base goal 3.000: the thumb moves to 1,4 '
        'beside 111 g', (tester) async {
      await openSheetFor(tester, goalKcal: 3000, seed: _proteinSet);

      expect(gramsBesideSlider(tester, _fatSlider), 111);
      expect(_perKg(tester, _fatSlider), 1.4);
      expect(fatThumb(tester), closeTo(1.4, 0.01));
    });

    testWidgets('N9: automatic fat, the result beyond the largest value of '
        'the slider: the thumb stands at its end, the text keeps the real '
        'grams and g/kg', (tester) async {
      await openSheetFor(tester, goalKcal: 4500, seed: _proteinSet);

      final slider = tester.widget<Slider>(find.byKey(_fatSlider));
      final grams = readPreview(tester).macros[Macro.fat]!.grams;
      expect(grams / 80, greaterThan(slider.max), reason: 'fixture');
      expect(fatThumb(tester), slider.max);
      expect(gramsBesideSlider(tester, _fatSlider), grams);
      expect(
        _perKg(tester, _fatSlider),
        double.parse((grams / 80).toStringAsFixed(1)),
      );
    });

    testWidgets('N9: set fat 0,8, base goal 1.700: the thumb stays at 0,8, '
        'the text says 56 g and 0,7 g/kg', (tester) async {
      await openSheetFor(tester, goalKcal: 1700, seed: _bothSet);

      expect(fatThumb(tester), closeTo(0.8, 0.01));
      expect(gramsBesideSlider(tester, _fatSlider), 56);
      expect(_perKg(tester, _fatSlider), 0.7);
    });

    testWidgets('N9: set fat 0,8, base goal 3.000: the thumb stays at 0,8, '
        'the text says 111 g and 1,4 g/kg', (tester) async {
      await openSheetFor(tester, goalKcal: 3000, seed: _bothSet);

      expect(fatThumb(tester), closeTo(0.8, 0.01));
      expect(gramsBesideSlider(tester, _fatSlider), 111);
      expect(_perKg(tester, _fatSlider), 1.4);
    });

    testWidgets('N9: dragging the fat thumb while the result is adjusted: '
        'the thumb stays under the finger', (tester) async {
      await openSheetFor(tester, goalKcal: 3000, seed: _proteinSet);
      final slider = tester.widget<Slider>(find.byKey(_fatSlider));
      final box = find.byKey(_fatSlider);
      await tester.ensureVisible(box);
      await tester.pump();

      // The finger goes down in the middle and pulls to the far left.
      final gesture = await tester.startGesture(tester.getCenter(box));
      await tester.pump();
      await gesture.moveBy(const Offset(-2000, 0));
      await tester.pump();
      expect(
        fatThumb(tester),
        slider.min,
        reason: 'under the finger, while down',
      );
      expect(
        gramsBesideSlider(tester, _fatSlider),
        greaterThan((slider.min * 80).round()),
        reason: 'fixture: the result is adjusted away from the thumb',
      );
      await gesture.up();
      await settle(tester);

      expect(fatThumb(tester), slider.min, reason: 'after the finger left');
    });
  });

  group('N10', () {
    testWidgets('N10: base goal 1.700: fat 56, carbs 100, protein 200 and the '
        'line that we lower fat', (tester) async {
      await openSheetFor(tester, goalKcal: 1700, seed: _bothSet);

      expect(readPreview(tester).grams, [56, 100, 200]);
      expect(_lines(tester), [_lowerDe]);
    });

    testWidgets('N10: base goal 3.000: fat 111, carbs 300, protein 200 and '
        'the line that we raise fat', (tester) async {
      await openSheetFor(tester, goalKcal: 3000, seed: _bothSet);

      expect(readPreview(tester).grams, [111, 300, 200]);
      expect(_lines(tester), [_raiseDe]);
    });

    testWidgets('N10: base goal 2.000: fat 64, carbs 156, protein 200 and no '
        'line', (tester) async {
      await openSheetFor(tester, goalKcal: 2000, seed: _bothSet);

      expect(readPreview(tester).grams, [64, 156, 200]);
      expect(_lines(tester), isEmpty);
    });

    testWidgets('N10: the same holds for automatic fat (1.700)', (
      tester,
    ) async {
      await openSheetFor(tester, goalKcal: 1700, seed: _proteinSet);

      expect(_lines(tester), [_lowerDe]);
    });

    testWidgets('N10: the same holds for automatic fat (3.000)', (
      tester,
    ) async {
      await openSheetFor(tester, goalKcal: 3000, seed: _proteinSet);

      expect(_lines(tester), [_raiseDe]);
    });

    testWidgets('N10: the "lower" line also shows when even the lowered fat '
        'leaves fewer than 100 g carbs', (tester) async {
      await openSheetFor(
        tester,
        goalKcal: 1000,
        seed: {'custom_protein_multiplier': 3.0},
      );

      expect(readPreview(tester).macros[Macro.carbs]!.grams, lessThan(100));
      expect(_lines(tester), [_lowerDe]);
    });

    testWidgets('N10: the line stands at the fat card, not at the protein '
        'card, and does not name the app', (tester) async {
      await openSheetFor(tester, goalKcal: 1700, seed: _bothSet);

      final line = find.text(_lowerDe);
      expect(line, findsOneWidget);
      final y = tester.getCenter(line).dy;
      final toFat = (y - tester.getCenter(find.byKey(_fatSlider)).dy).abs();
      final toProtein = (y - tester.getCenter(find.byKey(_proteinSlider)).dy)
          .abs();
      expect(toFat, lessThan(toProtein), reason: 'the line is at the fat card');
      expect(_lowerDe.toLowerCase(), isNot(contains('yamt')));
    });

    testWidgets('N10: English, base goal 1.700', (tester) async {
      await openSheetFor(
        tester,
        goalKcal: 1700,
        seed: _bothSet,
        locale: const Locale('en'),
      );

      expect(_lines(tester, english: true), [_lowerEn]);
    });

    testWidgets('N10: English, base goal 3.000', (tester) async {
      await openSheetFor(
        tester,
        goalKcal: 3000,
        seed: _bothSet,
        locale: const Locale('en'),
      );

      expect(_lines(tester, english: true), [_raiseEn]);
    });

    testWidgets('N10: English, base goal 2.000: no line', (tester) async {
      await openSheetFor(
        tester,
        goalKcal: 2000,
        seed: _bothSet,
        locale: const Locale('en'),
      );

      expect(_lines(tester, english: true), isEmpty);
    });
  });
}
