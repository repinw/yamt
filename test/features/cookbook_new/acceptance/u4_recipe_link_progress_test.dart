import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_progress_box.dart';
import 'package:yamt/features/cookbook_new/presentation/models/'
    'recipe_editor_route_args.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_link_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_link_failed_card.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';
import 'package:yamt/features/meal_templates/presentation/models/'
    'meal_template_import_review_args.dart';
import 'package:yamt/l10n/app_localizations.dart';
import 'package:yamt/l10n/app_localizations_de.dart';

// U4 of lib/core/widgets/CRITERIA.md: reading a recipe link uses the progress
// box. The pages around the flow are stubs that print what they received, so
// the tests see where the flow leads without the real editor and review.

const _link = 'https://example.com/rezepte/suppe';
const _readingLine = 'Rezept wird gelesen …';
const _retryFailedMessage = 'Rezeptdaten konnten nicht importiert werden.';

const _recipe = PreparedMealRecipeImport(
  recipeUrl: _link,
  title: 'Suppe',
  servings: 2,
  ingredients: ['200 g Mehl', '1 Zwiebel'],
  instructions: ['Kochen.'],
  instructionsPreview: ['Kochen.'],
);

const _noLines = PreparedMealRecipeImport(
  recipeUrl: _link,
  title: 'Suppe',
  servings: 2,
  ingredients: <String>[],
);

/// Reads a page when the test says so.
class _ControlledImporter extends PreparedMealRecipeImporter {
  new();

  final readings = <Completer<PreparedMealRecipeImport?>>[];

  @override
  Future<PreparedMealRecipeImport?> importRecipe(
    String recipeUrl, {
    String? localeName,
  }) {
    final reading = Completer<PreparedMealRecipeImport?>();
    readings.add(reading);
    return reading.future;
  }
}

class _Home extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Column(
        children: [
          const Text('HOME'),
          TextButton(
            key: const Key('u4-start'),
            onPressed: () => unawaited(RecipeLinkFlow.start(context, ref)),
            child: const Text('Aus Link'),
          ),
          TextButton(
            key: const Key('u4-read'),
            onPressed: () =>
                unawaited(RecipeLinkFlow.read(context, ref, _link)),
            child: const Text('Geteilter Link'),
          ),
        ],
      ),
    );
  }
}

/// Stands in for the editor of a new recipe, with the card of the real one.
class _EditorStub extends StatelessWidget {
  const new(this.args);

  final RecipeEditorRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text(
            'EDITOR|${args.recipeUrl}|${args.name}|${args.portions}|'
            '${args.sharedText}',
          ),
          if (args.recipeUrl case final url?)
            RecipeLinkFailedCard(
              recipeUrl: url,
              name: args.name,
              portions: args.portions,
            ),
        ],
      ),
    );
  }
}

class _Harness {
  const new(this.router, this.importer, this.app);

  final GoRouter router;
  final _ControlledImporter importer;
  final Widget app;
}

_Harness _build() {
  final importer = _ControlledImporter();
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const _Home()),
      GoRoute(
        path: AppRoutes.homeRecipeNew,
        builder: (_, state) =>
            _EditorStub(state.extra! as RecipeEditorRouteArgs),
      ),
      GoRoute(
        path: AppRoutes.homeInventoryTemplateImportReview,
        builder: (_, state) {
          final args = state.extra! as MealTemplateImportReviewArgs;
          return Scaffold(
            body: Text(
              'REVIEW|${args.preferredName}|${args.preferredPortions}',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.homeRecipe,
        builder: (_, _) => const Scaffold(body: Text('RECIPE')),
      ),
    ],
  );
  addTearDown(router.dispose);
  return _Harness(
    router,
    importer,
    MaterialApp.router(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      routerConfig: router,
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<_Harness> _pumpHome(WidgetTester tester) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
  final harness = _build();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preparedMealRecipeImporterProvider.overrideWithValue(harness.importer),
      ],
      child: harness.app,
    ),
  );
  await _settle(tester);
  return harness;
}

/// "Aus Link": types the link (and the optional name and portions) in the link
/// sheet and sends it off.
Future<void> _submitSheet(
  WidgetTester tester, {
  String name = '',
  String portions = '',
}) async {
  final de = AppLocalizationsDe();
  await tester.tap(find.byKey(const Key('u4-start')));
  await _settle(tester);
  await tester.enterText(
    find.widgetWithText(TextField, de.preparedMealTemplateRecipeUrlLabel).first,
    _link,
  );
  if (name.isNotEmpty) {
    await tester.tap(find.text(de.preparedMealTemplateAdvancedOptionsTitle));
    await _settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, de.preparedMealTemplateNameLabel).first,
      name,
    );
    await tester.enterText(
      find
          .widgetWithText(TextField, de.preparedMealTemplatePortionsLabel)
          .first,
      portions,
    );
  }
  final send = find.widgetWithText(
    FilledButton,
    de.preparedMealTemplateCreateFromRecipeAction,
  );
  await tester.ensureVisible(send);
  await tester.pump();
  await tester.tap(send);
  await _settle(tester);
}

Future<void> _tapShared(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('u4-read')));
  await _settle(tester);
}

Future<void> _tapRetry(WidgetTester tester) async {
  await tester.tap(find.byKey(RecipeLinkFailedCard.retryKey));
  await _settle(tester);
}

/// Opens the editor with the card by a shared link that cannot be read.
Future<void> _openEditorWithCard(WidgetTester tester, _Harness harness) async {
  await _tapShared(tester);
  harness.importer.readings.last.complete(null);
  await _settle(tester);
  expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
}

void _expectBox() {
  expect(find.byKey(AppProgressBox.cancelKey), findsOneWidget);
  expect(find.text(_readingLine), findsOneWidget);
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
}

void _expectNoBox() {
  expect(find.byKey(AppProgressBox.cancelKey), findsNothing);
  expect(find.text(_readingLine), findsNothing);
}

Future<void> _cancelBy(WidgetTester tester, String way) async {
  if (way == 'Abbrechen') {
    await tester.tap(find.byKey(AppProgressBox.cancelKey));
  } else {
    await tester.binding.handlePopRoute();
  }
  await _settle(tester);
}

void main() {
  group('U4 "Aus Link"', () {
    testWidgets('U4: the box shows the line, "Abbrechen" and blocks the page; '
        'the scrim does nothing', (tester) async {
      final harness = await _pumpHome(tester);
      await _submitSheet(tester);

      _expectBox();
      await tester.tapAt(const Offset(5, 5));
      await _settle(tester);
      _expectBox();
      expect(harness.importer.readings, hasLength(1));
    });

    testWidgets('U4: a page with ingredient lines opens the review with the '
        'typed name and portions', (tester) async {
      final harness = await _pumpHome(tester);
      await _submitSheet(tester, name: 'Omas Suppe', portions: '6');
      _expectBox();

      harness.importer.readings.single.complete(_recipe);
      await _settle(tester);

      _expectNoBox();
      expect(find.text('REVIEW|Omas Suppe|6'), findsOneWidget);
    });

    for (final ending in <String, PreparedMealRecipeImport?>{
      'cannot be read': null,
      'has no ingredient lines': _noLines,
    }.entries) {
      testWidgets('U4: a page that ${ending.key} opens the editor with the '
          'link, name, portions and the card', (tester) async {
        final harness = await _pumpHome(tester);
        await _submitSheet(tester, name: 'Omas Suppe', portions: '6');

        harness.importer.readings.single.complete(ending.value);
        await _settle(tester);

        _expectNoBox();
        expect(find.text('EDITOR|$_link|Omas Suppe|6|null'), findsOneWidget);
        expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
        expect(
          find.text('Von dieser Seite konnten wir nichts lesen'),
          findsOneWidget,
        );
      });
    }

    testWidgets('U4: a failing reading closes the box and opens the editor '
        'with the card', (tester) async {
      final harness = await _pumpHome(tester);
      await _submitSheet(tester, name: 'Omas Suppe', portions: '6');

      harness.importer.readings.single.completeError(StateError('boom'));
      await _settle(tester);

      _expectNoBox();
      expect(find.text('EDITOR|$_link|Omas Suppe|6|null'), findsOneWidget);
      expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
    });

    for (final way in ['Abbrechen', 'system back']) {
      testWidgets('U4: $way stays on the page, no editor, review or message, '
          'and a late page opens nothing', (tester) async {
        final harness = await _pumpHome(tester);
        await _submitSheet(tester);

        await _cancelBy(tester, way);

        _expectNoBox();
        expect(find.text('HOME'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.textContaining('EDITOR'), findsNothing);
        expect(find.textContaining('REVIEW'), findsNothing);
        expect(find.text(_retryFailedMessage), findsNothing);

        harness.importer.readings.single.complete(_recipe);
        await _settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('HOME'), findsOneWidget);
        expect(find.textContaining('REVIEW'), findsNothing);
        expect(find.textContaining('EDITOR'), findsNothing);
      });

      testWidgets('U4: $way, then a failing page opens no editor and shows no '
          'message', (tester) async {
        final harness = await _pumpHome(tester);
        await _submitSheet(tester);

        await _cancelBy(tester, way);
        harness.importer.readings.single.completeError(StateError('late'));
        await _settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('HOME'), findsOneWidget);
        expect(find.textContaining('EDITOR'), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
      });
    }
  });

  group('U4 shared link', () {
    testWidgets('U4: a page with ingredient lines opens the review', (
      tester,
    ) async {
      final harness = await _pumpHome(tester);
      await _tapShared(tester);
      _expectBox();

      harness.importer.readings.single.complete(_recipe);
      await _settle(tester);

      _expectNoBox();
      expect(find.text('REVIEW||null'), findsOneWidget);
    });

    for (final ending in <String, PreparedMealRecipeImport?>{
      'cannot be read': null,
      'has no ingredient lines': _noLines,
    }.entries) {
      testWidgets('U4: a page that ${ending.key} opens the editor with the '
          'link and the card', (tester) async {
        final harness = await _pumpHome(tester);
        await _tapShared(tester);

        harness.importer.readings.single.complete(ending.value);
        await _settle(tester);

        _expectNoBox();
        expect(find.text('EDITOR|$_link||null|null'), findsOneWidget);
        expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
      });
    }

    testWidgets('U4: a failing reading opens the editor with the card', (
      tester,
    ) async {
      final harness = await _pumpHome(tester);
      await _tapShared(tester);

      harness.importer.readings.single.completeError(StateError('boom'));
      await _settle(tester);

      _expectNoBox();
      expect(find.text('EDITOR|$_link||null|null'), findsOneWidget);
      expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
    });

    for (final way in ['Abbrechen', 'system back']) {
      testWidgets('U4: $way leaves everything as it was, nothing opens', (
        tester,
      ) async {
        final harness = await _pumpHome(tester);
        await _tapShared(tester);

        await _cancelBy(tester, way);

        _expectNoBox();
        expect(find.text('HOME'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.textContaining('EDITOR'), findsNothing);
        expect(find.textContaining('REVIEW'), findsNothing);

        harness.importer.readings.single.complete(_recipe);
        await _settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('HOME'), findsOneWidget);
        expect(find.textContaining('REVIEW'), findsNothing);
      });
    }

    testWidgets('U4: a text shared meanwhile opens its editor above the box; '
        'when the reading ends only the box goes and the review opens above '
        'the editor', (tester) async {
      final harness = await _pumpHome(tester);
      await _tapShared(tester);
      _expectBox();

      unawaited(
        harness.router.push<void>(
          AppRoutes.homeRecipeNew,
          extra: const RecipeEditorRouteArgs(sharedText: 'Mehl und Eier'),
        ),
      );
      await _settle(tester);
      expect(find.text('EDITOR|null||null|Mehl und Eier'), findsOneWidget);

      harness.importer.readings.single.complete(_recipe);
      await _settle(tester);

      _expectNoBox();
      expect(find.text('REVIEW||null'), findsOneWidget);
      // The editor lies below the review and is still there.
      expect(
        find.text('EDITOR|null||null|Mehl und Eier', skipOffstage: false),
        findsOneWidget,
      );

      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.text('EDITOR|null||null|Mehl und Eier'), findsOneWidget);
    });
  });

  group('U4 "Nochmal versuchen"', () {
    testWidgets('U4: the box shows while the page is read again', (
      tester,
    ) async {
      final harness = await _pumpHome(tester);
      await _openEditorWithCard(tester, harness);

      await _tapRetry(tester);

      _expectBox();
      expect(harness.importer.readings, hasLength(2));
    });

    testWidgets('U4: a page with ingredient lines opens the review above the '
        'editor', (tester) async {
      final harness = await _pumpHome(tester);
      await _openEditorWithCard(tester, harness);
      await _tapRetry(tester);

      harness.importer.readings.last.complete(_recipe);
      await _settle(tester);

      _expectNoBox();
      expect(find.text('REVIEW||null'), findsOneWidget);
    });

    for (final ending in <String, PreparedMealRecipeImport?>{
      'cannot be read': null,
      'has no ingredient lines': _noLines,
    }.entries) {
      testWidgets('U4: a page that ${ending.key} keeps the editor with its '
          'card and shows the import message', (tester) async {
        final harness = await _pumpHome(tester);
        await _openEditorWithCard(tester, harness);
        await _tapRetry(tester);

        harness.importer.readings.last.complete(ending.value);
        await _settle(tester);

        _expectNoBox();
        expect(find.text('EDITOR|$_link||null|null'), findsOneWidget);
        expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
        expect(find.text(_retryFailedMessage), findsOneWidget);
      });
    }

    testWidgets('U4: a failing reading keeps the editor and shows the import '
        'message', (tester) async {
      final harness = await _pumpHome(tester);
      await _openEditorWithCard(tester, harness);
      await _tapRetry(tester);

      harness.importer.readings.last.completeError(StateError('boom'));
      await _settle(tester);

      _expectNoBox();
      expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
      expect(find.text(_retryFailedMessage), findsOneWidget);
    });

    for (final way in ['Abbrechen', 'system back']) {
      testWidgets('U4: $way keeps the editor and its card, no message, and a '
          'late page opens nothing', (tester) async {
        final harness = await _pumpHome(tester);
        await _openEditorWithCard(tester, harness);
        await _tapRetry(tester);

        await _cancelBy(tester, way);

        _expectNoBox();
        expect(find.text('EDITOR|$_link||null|null'), findsOneWidget);
        expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
        expect(find.text(_retryFailedMessage), findsNothing);
        expect(find.byType(SnackBar), findsNothing);

        harness.importer.readings.last.complete(_recipe);
        await _settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.textContaining('REVIEW'), findsNothing);
        expect(find.text(_retryFailedMessage), findsNothing);
        expect(find.byKey(RecipeLinkFailedCard.cardKey), findsOneWidget);
      });
    }
  });
}
