import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_guided_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_header.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_ingredients_step.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/system_back_test_utils.dart';

const _homeKey = ValueKey<String>('guided-test-home');

/// A home page with the guided page pushed above it.
Future<void> _open(WidgetTester tester) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          key: _homeKey,
          body: TextButton(
            onPressed: () => context.push('/guided'),
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(
        path: '/guided',
        builder: (context, state) => const RecipeGuidedPage(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          FakePreparedMealTemplateRepository(),
        ),
      ],
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _typeName(WidgetTester tester, String name) async {
  await tester.enterText(find.byKey(RecipeEditorHeader.nameKey), name);
  await tester.pump();
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(RecipeGuidedPage.nextKey));
  await tester.pumpAndSettle();
}

Future<void> _leave(WidgetTester tester) async {
  await tester.tap(find.byKey(RecipeGuidedPage.leaveKey));
  await tester.pumpAndSettle();
}

Future<void> _toIngredients(WidgetTester tester) async {
  await _typeName(tester, 'Nudelsalat');
  await _next(tester);
}

void main() {
  final home = find.byKey(_homeKey);
  final onPage1 = find.text('Neues Rezept · 1 von 3');
  final onPage2 = find.text('Nudelsalat · 2 von 3');
  final discardAsk = find.text('Rezept verwerfen?');

  testWidgets('the back button of page 2 goes to page 1 and keeps the name', (
    tester,
  ) async {
    await _open(tester);
    await _toIngredients(tester);
    expect(onPage2, findsOneWidget);
    expect(find.byTooltip('Zurück'), findsOneWidget);

    await _leave(tester);

    expect(onPage1, findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(RecipeEditorHeader.nameKey))
          .controller!
          .text,
      'Nudelsalat',
    );
    expect(home, findsNothing);
  });

  testWidgets('the back button of page 3 goes to page 2', (tester) async {
    await _open(tester);
    await _toIngredients(tester);
    await tester.enterText(
      find.byKey(RecipeGuidedIngredientsStep.addKey),
      '200 g Nudeln',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await _next(tester);
    expect(find.text('Nudelsalat · 3 von 3 · freiwillig'), findsOneWidget);

    await _leave(tester);

    expect(onPage2, findsOneWidget);
    expect(find.text('200 g Nudeln'), findsOneWidget);
  });

  testWidgets('the close button of an untouched page 1 leaves at once', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byTooltip('Schließen'), findsOneWidget);

    await _leave(tester);

    expect(discardAsk, findsNothing);
    expect(home, findsOneWidget);
  });

  testWidgets('the close button asks before it drops a typed name; '
      '"Abbrechen" stays', (tester) async {
    await _open(tester);
    await _typeName(tester, 'Nudelsalat');

    await _leave(tester);

    expect(discardAsk, findsOneWidget);
    expect(
      find.text('Deine Änderungen werden nicht gespeichert.'),
      findsOneWidget,
    );

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Text && (w.data ?? '').toLowerCase() == 'abbrechen',
      ),
    );
    await tester.pumpAndSettle();

    expect(discardAsk, findsNothing);
    expect(onPage1, findsOneWidget);
    expect(home, findsNothing);
  });

  testWidgets('"Verwerfen" leaves the guided page', (tester) async {
    await _open(tester);
    await _typeName(tester, 'Nudelsalat');
    await _leave(tester);

    await tester.tap(find.text('Verwerfen'));
    await tester.pumpAndSettle();

    expect(home, findsOneWidget);
    expect(onPage1, findsNothing);
  });

  testWidgets('system back on page 2 goes to page 1, not out', (tester) async {
    await _open(tester);
    await _toIngredients(tester);

    await pressSystemBack(tester);

    expect(onPage1, findsOneWidget);
    expect(home, findsNothing);
    expect(discardAsk, findsNothing);
  });

  testWidgets('system back on an untouched page 1 leaves at once', (
    tester,
  ) async {
    await _open(tester);

    await pressSystemBack(tester);

    expect(discardAsk, findsNothing);
    expect(home, findsOneWidget);
  });

  testWidgets('system back on page 1 with a typed name asks first', (
    tester,
  ) async {
    await _open(tester);
    await _typeName(tester, 'Nudelsalat');

    await pressSystemBack(tester);

    expect(discardAsk, findsOneWidget);
    expect(home, findsNothing);

    await tester.tap(find.text('Verwerfen'));
    await tester.pumpAndSettle();

    expect(home, findsOneWidget);
  });
}
