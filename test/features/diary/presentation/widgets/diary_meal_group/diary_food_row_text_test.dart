// DiaryFoodRowValues (K152): the amount stands at the right end of the
// macro line while both fit there, else on a line of its own under the
// macros; it is never cut and nothing overflows.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _name = Key('name');

Future<void> _pump(
  WidgetTester tester,
  double width, {
  double scale = 1,
  String amount = '150 g',
  String name = 'Haferflocken mit Milch und frischen Beeren und Honig',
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
            details: Text(name, key: _name),
            values: DiaryFoodRowValues(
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
  ),
);

/// The Text that reads [words], with no-break spaces read as spaces.
Finder _textOf(String words) => find.byWidgetPredicate(
  (w) => w is Text && (w.data ?? '').replaceAll('\u00A0', ' ') == words,
  description: 'a text "$words"',
);

void main() {
  testWidgets('K152: the amount stands at the right end of the macro line, '
      'under the name', (tester) async {
    await _pump(tester, 600);

    final name = tester.getRect(find.byKey(_name));
    final macros = tester.getRect(find.byType(DiaryMacroSummary));
    final amount = tester.getRect(_textOf('150 g'));
    expect(macros.top, greaterThanOrEqualTo(name.bottom - 0.5));
    expect(macros.left, closeTo(name.left, 0.5));
    expect(amount.center.dy, closeTo(macros.center.dy, 2));
    expect(amount.right, closeTo(600, 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('K152: without room beside the macros the amount stands under '
      'them at the right end', (tester) async {
    await _pump(tester, 180);

    final macros = tester.getRect(find.byType(DiaryMacroSummary));
    final amount = tester.getRect(_textOf('150 g'));
    expect(amount.top, greaterThanOrEqualTo(macros.bottom - 0.5));
    expect(amount.right, closeTo(180, 0.5));
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('K152: an amount wider than the row is whole, not cut '
        '(text size $scale)', (tester) async {
      const words = '1× 250 g Große Portion mit Beilage und Soße';
      await _pump(tester, 276, scale: scale, amount: words, name: 'Reis');

      final amount = _textOf(words);
      expect(amount, findsOneWidget);
      expect(
        tester.renderObject<RenderParagraph>(amount).didExceedMaxLines,
        isFalse,
      );
      final rect = tester.getRect(amount);
      expect(rect.left, greaterThanOrEqualTo(-0.5));
      expect(rect.right, lessThanOrEqualTo(276.5));
      expect(tester.takeException(), isNull);
    });
  }
}
