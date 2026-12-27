import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_value_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/look_text_checks.dart';

Future<String> _line(
  WidgetTester tester,
  NutritionFacts? values, {
  String? kcalText,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CookbookRecipeValueLine(values: values, kcalText: kcalText),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return [
    for (final element
        in find
            .descendant(
              of: find.byType(CookbookRecipeValueLine),
              matching: find.byType(RichText),
            )
            .evaluate())
      plainWords((element.widget as RichText).text.toPlainText()),
  ].join(' | ');
}

AppLocalizations get _de => lookupAppLocalizations(const Locale('de'));

void main() {
  testWidgets('the line shows no kcal, also when the bar has them', (
    tester,
  ) async {
    final line = await _line(
      tester,
      const NutritionFacts(kcal: 351, fat: 22, carbs: 17, protein: 22),
      kcalText: '351 kcal',
    );
    expect(line, isNot(contains('kcal')));
    expect(line, contains('F 22'));
    expect(line, contains('K 17'));
    expect(line, contains('E 22'));
  });

  testWidgets('only some macros: the known ones show, the others no 0', (
    tester,
  ) async {
    final line = await _line(
      tester,
      const NutritionFacts(kcal: 351, carbs: 17, protein: 22),
      kcalText: '351 kcal',
    );
    expect(line, contains('17'));
    expect(line, contains('22'));
    expect(line, isNot(contains('F 0')));
    expect(line, isNot(contains('kcal')));
  });

  testWidgets('only some macros: they keep the order F, K, E', (tester) async {
    final noFat = await _line(
      tester,
      const NutritionFacts(kcal: 351, carbs: 17, protein: 22),
      kcalText: '351 kcal',
    );
    expect(noFat, 'K 17 | E 22');

    final noCarbs = await _line(
      tester,
      const NutritionFacts(kcal: 351, fat: 22, protein: 19),
      kcalText: '351 kcal',
    );
    expect(noCarbs, 'F 22 | E 19');
  });

  testWidgets('macros without kcal: "kcal offen" and the macros', (
    tester,
  ) async {
    final line = await _line(tester, const NutritionFacts(protein: 12, fat: 3));
    expect(line, contains('kcal offen'));
    expect(line, contains('12'));
    expect(line, contains('3'));
  });

  testWidgets('nothing known: only "kcal offen"', (tester) async {
    final line = await _line(tester, null);
    expect(line, 'kcal offen');
  });

  group('cookbookKcalText: what the bar says', () {
    String? text(NutritionFacts? values, {required bool estimated}) =>
        cookbookKcalText(_de, values, isEstimated: estimated);

    test('a cooked value has no "≈", an estimate has', () {
      expect(
        text(const NutritionFacts(kcal: 351), estimated: false),
        '351 kcal',
      );
      expect(
        text(const NutritionFacts(kcal: 324), estimated: true),
        '≈ 324 kcal',
      );
    });

    test('values from 1000 on have the thousands point', () {
      expect(
        text(const NutritionFacts(kcal: 3480), estimated: false),
        '3.480 kcal',
      );
      expect(
        text(const NutritionFacts(kcal: 3480), estimated: true),
        '≈ 3.480 kcal',
      );
    });

    test('unknown, 0 and a value that rounds to 0 give no bar', () {
      expect(text(null, estimated: false), isNull);
      expect(text(const NutritionFacts(protein: 9), estimated: false), isNull);
      expect(text(const NutritionFacts(kcal: 0), estimated: true), isNull);
      expect(text(const NutritionFacts(kcal: 0.4), estimated: false), isNull);
    });
  });
}
