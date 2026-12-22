import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_eat_calculator.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_portion_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../support/prepared_meal_test_data.dart';

/// K76: "Alles/Rest" means everything that is left. After eating by weight
/// the rest is a fraction such as 4/3; the dialog must hand back at least
/// that, so that the page asks "… wegwerfen?" and deletes the meal.
Future<num?> _fillRestAndThrowAway(WidgetTester tester, num remaining) async {
  num? result;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showPreparedMealPortionDialog(
                  context: context,
                  meal: preparedMealTestData(remainingPortions: remaining),
                  title: 'Portionen wegwerfen',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  await tester.tap(
    find.byKey(const Key('prepared_meal_portion_dialog_fill_button')),
  );
  await tester.pump();
  await tester.tap(find.text('Wegwerfen'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(
    find.byType(AlertDialog),
    findsNothing,
    reason: 'the dialog took the value and closed',
  );
  return result;
}

void main() {
  testWidgets('K76: "Alles/Rest" with 2/3 portions left is accepted and '
      'takes everything', (tester) async {
    const remaining = 2 / 3;
    final result = await _fillRestAndThrowAway(tester, remaining);

    expect(
      result,
      isNotNull,
      reason:
          '"Alles/Rest" fills 0,667, which is more than is left, so the '
          'dialog refuses it',
    );
    expect(result! >= remaining, isTrue);
  });

  testWidgets('K76: "Alles/Rest" with 4/3 portions left takes everything, '
      'not a hair less', (tester) async {
    const remaining = 4 / 3;
    final result = await _fillRestAndThrowAway(tester, remaining);

    expect(result, isNotNull);
    expect(
      result! >= remaining,
      isTrue,
      reason:
          '"Alles/Rest" fills 1,333, which leaves a tiny rest, so the '
          'page skips the question and keeps the meal',
    );
  });

  test('eating by weight can leave 4/3 portions, which is the case above', () {
    final meal = preparedMealTestData(totalPortions: 2)
        .copyWith(finalNetWeight: 900);
    final eaten = PreparedMealEatCalculator(meal).gramsToPortions(300)!;

    final rest = meal.remainingPortions - eaten;

    expect(rest, closeTo(4 / 3, 1e-9));
    expect(rest, isNot(1.333));
  });
}
