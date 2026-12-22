import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

final _lunchOnTheTwentieth = ProductSearchHubRouteArgs.diary(
  preselectedMealType: MealType.lunch,
  preselectedLoggedAt: DateTime(2026, 12, 20, 12),
);

int _left(CollectApp app, String name) => [
  for (final item in app.vorrat.items)
    if (item.name == name) item.currentAmount,
].fold(0, (sum, amount) => sum + amount);

void _expectNoQuestion() {
  expect(find.byType(AlertDialog), findsNothing, reason: 'no question');
  expect(find.byType(BottomSheet), findsNothing, reason: 'no question');
  expect(find.text('Nein'), findsNothing);
  expect(find.text('Nicht jetzt'), findsNothing);
}

void main() {
  searchTest('K30: "Ins Tagebuch" saves everything at once, on the chosen '
      'day and meal, and closes the search', (tester) async {
    final app = await openCollecting(
      tester,
      _lunchOnTheTwentieth,
      hits: appleAndRice(),
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Reis');
    await collect(tester, 'Uncle');
    expect(app.diary.entries, isEmpty, reason: 'nothing saved before');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    final entries = app.diary.entries;
    expect(entries.map((e) => (e.name, e.consumedAmount)), [
      ('Apfel', 90.0),
      ('Reis', 160.0),
    ]);
    for (final entry in entries) {
      expect(entry.mealType, MealType.lunch);
      expect(
        DateUtils.dateOnly(entry.loggedAt),
        DateTime(2026, 12, 20),
        reason: 'the chosen day',
      );
    }
    expect(find.byKey(searchFieldKey), findsNothing, reason: 'search closed');
    expect(find.byKey(openPageButtonKey), findsOneWidget);
    _expectNoQuestion();
  });

  searchTest('K30: "Ins Tagebuch" in the list saves the same', (tester) async {
    final app = await openCollecting(tester, essen, hits: appleAndRice());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await openList(tester, 1);
    await tester.tap(find.text('Ins Tagebuch 52 kcal'));
    await settle(tester);
    expect(app.diary.entries.map((e) => e.name), ['Apfel']);
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });

  final packs = <String, (int, int, int)>{
    'own pack "Skyr", 500 g left, 150 g': (500, 150, 350),
    'own pack "Skyr", 100 g left, 100 g': (100, 100, 0),
  };
  for (final entry in packs.entries) {
    searchTest('K30: ${entry.key}: diary and Vorrat', (tester) async {
      final (left, eaten, remains) = entry.value;
      final app = await openCollecting(
        tester,
        essen,
        vorrat: [vorratFood('Skyr', left: left, initial: 500, serving: 150)],
      );
      await typeSearch(tester, 'Skyr');
      await collect(tester, 'Skyr');
      await tester.tap(find.text('Ins Tagebuch'));
      await settle(tester);
      expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
        ('Skyr', eaten.toDouble()),
      ]);
      expect(_left(app, 'Skyr'), remains);
      _expectNoQuestion();
    });
  }

  searchTest('K30: a new food with a pack of 500 g: no rest question', (
    tester,
  ) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: [
        hit(
          'Skyr',
          brand: 'Milbona',
          size: '500 g',
          serving: 150,
          nutrition: label(kcal: 63),
        ),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries, hasLength(1));
    _expectNoQuestion();
    expect(app.vorrat.items, isEmpty, reason: 'no rest kept');
  });

  searchTest('K30: an own pack that falls below "Fast leer": no shopping '
      'question', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', left: 150, initial: 500, serving: 150)],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Menge Skyr ändern'));
    await settle(tester);
    await typeInSheet(tester, '100');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);
    expect(_left(app, 'Skyr'), 50);
    _expectNoQuestion();
  });

  searchTest('K32: the second of three saves fails: a message, the search '
      'stays, nothing doubled after the retry', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      failDiaryAt: 2,
      hits: [
        hit('Apfel', brand: 'Vergro', nutrition: label(kcal: 58)),
        hit('Reis', brand: 'Uncle', nutrition: label(kcal: 117)),
        hit('Brot', brand: 'Lieken', nutrition: label(kcal: 207)),
      ],
    );
    for (final entry in [
      ('Apfel', 'Vergro'),
      ('Reis', 'Uncle'),
      ('Brot', 'Lieken'),
    ]) {
      await typeSearch(tester, entry.$1);
      await collect(tester, entry.$2);
    }
    expect(barOf(3), findsWidgets);

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(find.byType(SnackBar), findsOneWidget, reason: 'a message shows');
    expect(find.textContaining('StateError'), findsNothing);
    expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'stays open');
    final saved = app.diary.entries.length;
    expect(saved, lessThan(3));
    expect(barOf(3 - saved), findsWidgets, reason: 'the rest stays collected');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => e.name).toList()..sort(), [
      'Apfel',
      'Brot',
      'Reis',
    ], reason: 'each food once');
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });

  searchTest('K32: the same in the Vorrat: the second new food fails', (
    tester,
  ) async {
    final app = await openCollecting(
      tester,
      ways['Vorrat']!,
      failVorratAt: 2,
      hits: [
        hit(
          'Skyr',
          brand: 'Milbona',
          size: '500 g',
          nutrition: label(kcal: 63),
        ),
        hit(
          'Quark',
          brand: 'Milbona',
          size: '250 g',
          nutrition: label(kcal: 67),
        ),
        hit(
          'Kefir',
          brand: 'Milbona',
          size: '500 g',
          nutrition: label(kcal: 50),
        ),
      ],
    );
    for (final (word, brand) in [
      ('Skyr', 'Milbona'),
      ('Quark', 'Elinas'),
      ('Kefir', 'Bauer'),
    ]) {
      await typeSearch(tester, word);
      await collect(tester, brand);
    }
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byKey(searchFieldKey), findsOneWidget);
    final saved = app.vorrat.items.length;
    expect(saved, lessThan(3));
    expect(barOf(3 - saved), findsWidgets);

    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    expect(app.vorrat.items.map((i) => i.name).toList()..sort(), [
      'Kefir',
      'Quark',
      'Skyr',
    ], reason: 'each food once');
  });
}
