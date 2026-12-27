import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_done_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../support/prepared_meal_test_data.dart';
import '../../recipes/cook_run_fixtures.dart';

PreparedMeal _meal({
  String name = 'Eintopf',
  int portions = 4,
  bool? inPieces,
  double kcal = 800,
}) => preparedMealTestData(name: name, totalPortions: portions).copyWith(
  totalKcal: kcal,
  totalProtein: 40,
  totalCarbs: 80,
  totalFat: 20,
  servedInPieces: inPieces,
);

Future<AppLocalizations> _pump(
  WidgetTester tester,
  List<PreparedMeal> meals, {
  bool inCookbook = false,
  double textScale = 1,
}) async {
  final finished = (meals: meals, inCookbook: inCookbook, recipeId: null);
  final view = buildKochmodusView(
    run: buildCookRun(),
    saved: false,
    ended: true,
    busy: false,
    reopened: false,
    finished: finished,
    tab: null,
    items: const [],
    otherReservations: const {},
    utensils: const [],
    parser: const TemplateIngredientParser(),
  );
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: Scaffold(
          body: KochmodusDoneView(
            target: const KochmodusTarget.run('r'),
            view: view,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return AppLocalizations.of(tester.element(find.byType(KochmodusDoneView)))!;
}

// The top left of the first text that reads [text] or holds it in a span.
Offset _at(WidgetTester tester, String text) =>
    tester.getTopLeft(find.textContaining(text, findRichText: true).first);

// The style of the span that reads exactly [text], e.g. "5 g" in "5 g fat".
TextStyle? _spanStyle(WidgetTester tester, String text) {
  TextStyle? found;
  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    rich.text.visitChildren((span) {
      if (span is TextSpan && span.text == text) found = span.style;
      return true;
    });
  }
  return found;
}

void main() {
  testWidgets('K47: names the count with the kcal of one portion and the '
      'macros', (tester) async {
    final l10n = await _pump(tester, [_meal()]);

    // 800 kcal in 4 portions.
    expect(
      find.text(keepNumbersWithUnits(l10n.kochmodusDonePortionsKcal(4, '200'))),
      findsOneWidget,
    );
    expect(find.text(l10n.kochmodusDoneMealInStock('Eintopf')), findsOneWidget);
    for (final grams in ['10 g', '20 g', '5 g']) {
      expect(_spanStyle(tester, grams), isNotNull, reason: grams);
    }
  });

  testWidgets('K47: the macros follow the kcal line as fat, carbs, protein', (
    tester,
  ) async {
    final l10n = await _pump(tester, [_meal()]);

    final order = [
      _at(
        tester,
        keepNumbersWithUnits(l10n.kochmodusDonePortionsKcal(4, '200')),
      ),
      _at(tester, '5 g'),
      _at(tester, '20 g'),
      _at(tester, '10 g'),
    ];
    for (var i = 1; i < order.length; i++) {
      final before = order[i - 1];
      final after = order[i];
      final later =
          after.dy > before.dy + 1 ||
          ((after.dy - before.dy).abs() <= 1 && after.dx > before.dx);
      expect(later, isTrue, reason: 'kcal, fat, carbs, protein in order');
    }
  });

  testWidgets('K47: the grams of the macros stand in the macro colours', (
    tester,
  ) async {
    await _pump(tester, [_meal()]);
    final tones = MacroGrams.textColors(
      tester.element(find.byType(KochmodusDoneView)),
    );

    Color? colorOf(String text) => _spanStyle(tester, text)?.color;
    expect(colorOf('5 g'), tones.fat);
    expect(colorOf('20 g'), tones.carbs);
    expect(colorOf('10 g'), tones.protein);
  });

  testWidgets('K47: a meal in pieces counts pieces with the kcal of one', (
    tester,
  ) async {
    final l10n = await _pump(tester, [
      _meal(name: 'Kekse', portions: 8, inPieces: true),
    ]);

    expect(
      find.text(keepNumbersWithUnits(l10n.kochmodusDonePiecesKcal(8, '100'))),
      findsOneWidget,
    );
    expect(find.text(l10n.kochmodusDonePieces(8, 'Kekse')), findsOneWidget);
    expect(find.textContaining('portion'), findsNothing);
  });

  testWidgets('K47: one portion says "1 portion · … kcal"', (tester) async {
    final l10n = await _pump(tester, [_meal(portions: 1)]);

    expect(
      find.text(keepNumbersWithUnits(l10n.kochmodusDonePortionsKcal(1, '800'))),
      findsOneWidget,
    );
  });

  testWidgets('K47: without a known weight there are no grams', (tester) async {
    final l10n = await _pump(tester, [_meal()]);

    expect(find.text(l10n.kochmodusDoneInEachPortion), findsNothing);
    expect(find.text(l10n.kochmodusDoneInOnePortion), findsNothing);
    // It begins with the count and the kcal.
    expect(
      find.text(keepNumbersWithUnits(l10n.kochmodusDonePortionsKcal(4, '200'))),
      findsOneWidget,
    );
  });

  testWidgets('K46: meals begun with "Danach in Dosen" name no container', (
    tester,
  ) async {
    expect(find.text('200 kcal per container'), findsNothing);
    expect(find.textContaining('Dose'), findsNothing);
  });

  testWidgets('K47: two meals show one block each, in the order of the '
      'pots, with their own name, count, kcal and macros', (tester) async {
    final l10n = await _pump(tester, [
      _meal(),
      _meal(name: 'Kekse', portions: 8, inPieces: true, kcal: 400),
    ]);

    expect(
      find.text(keepNumbersWithUnits(l10n.kochmodusDonePortionsKcal(4, '200'))),
      findsOneWidget,
    );
    expect(
      find.text(keepNumbersWithUnits(l10n.kochmodusDonePiecesKcal(8, '50'))),
      findsOneWidget,
    );
    expect(find.text(l10n.kochmodusDoneMealInStock('Eintopf')), findsOneWidget);
    expect(find.text(l10n.kochmodusDonePieces(8, 'Kekse')), findsOneWidget);
    expect(
      _at(
        tester,
        keepNumbersWithUnits(l10n.kochmodusDonePortionsKcal(4, '200')),
      ).dy,
      lessThan(
        _at(
          tester,
          keepNumbersWithUnits(l10n.kochmodusDonePiecesKcal(8, '50')),
        ).dy,
      ),
    );
  });

  testWidgets('K47: free cooking saved as a recipe says so', (tester) async {
    final l10n = await _pump(tester, [_meal()], inCookbook: true);

    expect(find.text(l10n.kochmodusDoneInCookbook), findsOneWidget);
  });

  testWidgets('K47: a meal without kcal shows only its sentence', (
    tester,
  ) async {
    final l10n = await _pump(tester, [_meal(kcal: 0)]);

    expect(find.text(l10n.kochmodusDonePortions(4, 'Eintopf')), findsOneWidget);
    expect(find.byType(MacroGrams), findsNothing);
    expect(find.textContaining('kcal'), findsNothing);
  });

  testWidgets('K49: at text scale 2 the kcal of one portion never splits from '
      '"kcal"', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var width = 280.0; width <= 480; width += 10) {
      tester.view.physicalSize = Size(width, 1600);
      await _pump(tester, [_meal(kcal: 1952)], textScale: 2);

      final line = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.textContaining('488'),
          matching: find.byType(RichText),
        ),
      );
      final text = line.text.toPlainText();
      // The line of the box of the characters from [start] to [end].
      double top(int start, int end) => line
          .getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: end),
          )
          .first
          .top;
      final number = text.indexOf('488');
      final unit = text.indexOf('kcal');
      expect(
        top(unit, unit + 4),
        top(number, number + 3),
        reason: 'at width $width "$text" breaks between number and unit',
      );
    }
  });
}
