import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/'
    'controllers/thrown_away_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_gone_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_vorrat_lists.dart';
import '../../../support/prepared_meal_test_data.dart';

/// A meal page that closes when its meal is gone.
class _MealPage extends ConsumerWidget {
  const new({this.id = 'meal-1', this.above});

  final String id;

  /// The id of a second meal page that this page opens on top.
  final String? above;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    PreparedMealGoneFlow.closeWhenGone(ref, context, id);
    return Scaffold(
      body: TextButton(
        onPressed: () => above != null
            ? Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => _MealPage(id: above!)),
              )
            : showDialog<void>(
                context: context,
                builder: (_) => const AlertDialog(content: Text('on top')),
              ),
        child: const Text('meal page'),
      ),
    );
  }
}

void main() {
  testWidgets('a gone meal closes its page and what is open on top', (
    tester,
  ) async {
    final meals = StreamController<List<PreparedMeal>>.broadcast();
    addTearDown(meals.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preparedMealsProvider.overrideWith(
            () => FakePreparedMeals(meals.stream),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const _MealPage()),
                ),
                child: const Text('home'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    meals.add([preparedMealTestData()]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('meal page'));
    await tester.pumpAndSettle();
    expect(find.text('on top'), findsOneWidget);

    meals.add(const []);
    await tester.pumpAndSettle();

    expect(find.text('on top'), findsNothing);
    expect(find.text('meal page'), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(find.text('Meal is no longer in stock'), findsOneWidget);
  });

  testWidgets('two stacked meal pages close together with one message', (
    tester,
  ) async {
    final meals = StreamController<List<PreparedMeal>>.broadcast();
    addTearDown(meals.close);
    final both = [preparedMealTestData(), preparedMealTestData(id: 'meal-2')];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preparedMealsProvider.overrideWith(
            () => FakePreparedMeals(meals.stream),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const _MealPage(above: 'meal-2'),
                  ),
                ),
                child: const Text('home'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    meals.add(both);
    await tester.pumpAndSettle();
    await tester.tap(find.text('meal page'));
    await tester.pumpAndSettle();
    expect(find.text('meal page'), findsOneWidget, reason: 'the upper page');

    meals.add(const []);
    await tester.pumpAndSettle();

    expect(find.text('meal page'), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(find.text('Meal is no longer in stock'), findsOneWidget);
  });

  testWidgets('two stacked pages of a thrown away meal close without a '
      'message and the mark ends', (tester) async {
    final meals = StreamController<List<PreparedMeal>>.broadcast();
    addTearDown(meals.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preparedMealsProvider.overrideWith(
            () => FakePreparedMeals(meals.stream),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const _MealPage(above: 'meal-1'),
                  ),
                ),
                child: const Text('home'),
              ),
            ),
          ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    meals.add([preparedMealTestData()]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('meal page'));
    await tester.pumpAndSettle();
    expect(find.text('meal page'), findsOneWidget, reason: 'the upper page');

    container.read(thrownAwayMealsControllerProvider.notifier).add('meal-1');
    meals.add(const []);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Meal is no longer in stock'), findsNothing);
    await tester.pumpAndSettle();

    expect(find.text('meal page'), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(find.text('Meal is no longer in stock'), findsNothing);
    expect(container.read(thrownAwayMealsControllerProvider), isEmpty);
  });
}
