// DiaryFoodRowText: the kcal stand beside the name while the name keeps at
// least AppSizes.foodRowNameMinWidth (scaled with the text); where it would
// keep less, kcal and amount stand under the name, right-aligned, and
// nothing overflows.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester, double width, {double scale = 1}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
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
              child: const DiaryFoodRowText(
                details: Text('Skyr', key: Key('name')),
                nameWidth: 0,
                kcalText: '190 kcal',
                amount: '150 g',
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  const name = Key('name');

  /// The width at which the name keeps exactly its minimum next to the
  /// figures.
  Future<double> edgeWidth(WidgetTester tester, double scale) async {
    await _pump(tester, 2000, scale: scale);
    final figures = tester.getRect(find.text('190 kcal')).width;
    return figures + AppSpacing.md + AppSizes.foodRowNameMinWidth * scale;
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('kcal and amount stand beside the name while the name keeps '
        'its minimum (scale $scale)', (tester) async {
      final edge = await edgeWidth(tester, scale);

      await _pump(tester, edge + 6, scale: scale);

      final nameRect = tester.getRect(find.byKey(name));
      final kcal = tester.getRect(find.text('190 kcal'));
      expect(kcal.left, greaterThanOrEqualTo(nameRect.right - 0.5));
      expect(
        kcal.top,
        lessThan(nameRect.bottom),
        reason: 'beside the name, in line with its first line',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('kcal and amount stand under the name, right-aligned, when '
        'the name would keep less (scale $scale)', (tester) async {
      final edge = await edgeWidth(tester, scale);

      await _pump(tester, edge - 6, scale: scale);

      final nameRect = tester.getRect(find.byKey(name));
      final kcal = tester.getRect(find.text('190 kcal'));
      final amount = tester.getRect(find.text('150 g'));
      expect(
        kcal.top,
        greaterThanOrEqualTo(nameRect.bottom - 0.5),
        reason: 'the kcal stand under the name',
      );
      expect(amount.top, greaterThanOrEqualTo(kcal.bottom - 0.5));
      expect(
        kcal.right,
        closeTo(edge - 6, 0.5),
        reason: 'right-aligned at the row edge',
      );
      expect(amount.right, closeTo(edge - 6, 0.5));
      expect(tester.takeException(), isNull);
    });
  }

  group('name of two lines, with macros', () {
    const longName = 'Haferflocken mit Milch und frischen Beeren und Honig';

    Future<void> pumpRow(
      WidgetTester tester,
      double width, {
      double scale = 1,
      String amount = '150 g',
      double nameWidth = 2000,
      String nameText = longName,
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
              child: DiaryFoodRowText(
                details: Text(nameText, key: name),
                nameWidth: nameWidth,
                kcalText: '190 kcal',
                amount: amount,
                macros: const DiaryMacroSummary(
                  protein: 16.5,
                  carbs: 5.6,
                  fat: 0.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('a name wider than its room: the amount stands under the '
        'kcal and the macros under the name', (tester) async {
      await pumpRow(tester, 328);

      final nameRect = tester.getRect(find.byKey(name));
      final kcal = tester.getRect(find.text('190 kcal'));
      final amount = tester.getRect(find.text('150 g'));
      expect(kcal.top, lessThan(nameRect.bottom), reason: 'kcal beside name');
      expect(amount.top, closeTo(kcal.bottom, 1.5));
      expect(amount.right, closeTo(kcal.right, 0.5));
      final macros = tester.getRect(find.byType(DiaryMacroSummary));
      expect(macros.top, closeTo(nameRect.bottom, 1.5));
      expect(macros.left, closeTo(nameRect.left, 0.5));
      expect(tester.takeException(), isNull);
    });

    /// The Text that reads [words], with no-break spaces read as spaces.
    Finder textOf(String words) => find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').replaceAll('\u00A0', ' ') == words,
      description: 'a text "$words"',
    );

    /// Fails when [words] is cut or runs out of the row [width].
    void expectWhole(WidgetTester tester, String words, double width) {
      final finder = textOf(words);
      expect(finder, findsOneWidget, reason: words);
      final paragraph = tester.renderObject<RenderParagraph>(finder);
      expect(paragraph.didExceedMaxLines, isFalse, reason: '"$words" is cut');
      final rect = tester.getRect(finder);
      expect(rect.left, greaterThanOrEqualTo(-0.5), reason: '"$words" left');
      expect(
        rect.right,
        lessThanOrEqualTo(width + 0.5),
        reason: '"$words" stays inside the row',
      );
    }

    for (final scale in [1.0, 2.0]) {
      for (final (kind, width) in [('eaten', 328.0), ('planned', 276.0)]) {
        testWidgets('a long amount at 360 dp ($kind row, scale $scale): '
            'nothing overflows, kcal and amount stay whole, the name keeps '
            'its smallest width', (tester) async {
          await pumpRow(
            tester,
            width,
            scale: scale,
            amount: '1× 250 g Große Portion',
          );

          expect(tester.takeException(), isNull);
          expectWhole(tester, '190 kcal', width);
          expectWhole(tester, '1× 250 g Große Portion', width);
          expect(
            tester.getRect(find.byKey(name)).width,
            greaterThanOrEqualTo(AppSizes.foodRowNameMinWidth * scale - 0.5),
            reason: 'the name keeps its smallest width',
          );
        });

        testWidgets('a one-line name with an amount wider than the row '
            '($kind row, scale $scale): the amount is whole, not cut', (
          tester,
        ) async {
          await pumpRow(
            tester,
            width,
            scale: scale,
            amount: '1× 250 g Große Portion mit Beilage und Soße',
            nameWidth: 30,
            nameText: 'Reis',
          );

          expect(tester.takeException(), isNull);
          expectWhole(tester, '190 kcal', width);
          expectWhole(
            tester,
            '1× 250 g Große Portion mit Beilage und Soße',
            width,
          );
        });
      }
    }
  });
}
