import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/features/inventory/domain/recipe_difference.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../inventory/domain/recipe_difference_fixtures.dart';

// F4: the difference line says what a Fassung changes against the Original.
// Every row of the table, through the difference and its German text.
void main() {
  late AppLocalizations de;

  setUpAll(() async {
    de = await AppLocalizations.delegate.load(const Locale('de'));
  });

  String line(
    List<RecipeDifferenceLine> lines, {
    int portions = 4,
    List<String> steps = originalSteps,
    double tolerance = 0,
  }) => recipeDifferenceText(
    differenceOf(lines, portions: portions, steps: steps, tolerance: tolerance),
    de,
  );

  final rest = [keep('800 g Spitzkohl'), keep('1 TL Kümmel')];
  final cabbage = keep('800 g Spitzkohl');
  final caraway = keep('1 TL Kümmel');

  test('F4: Hähnchenhack instead of Rinderhack, same amount', () {
    final lines = [from('500 g Rinderhack', '500 g Hähnchenhack'), ...rest];
    expect(line(lines), 'Hähnchenhack statt Rinderhack');
  });

  test('F4: without Kümmel', () {
    final lines = [keep('500 g Rinderhack'), cabbage];
    expect(line(lines), 'ohne Kümmel');
  });

  test('F4: both of the above', () {
    final lines = [from('500 g Rinderhack', '500 g Hähnchenhack'), cabbage];
    expect(line(lines), 'Hähnchenhack statt Rinderhack · ohne Kümmel');
  });

  test('F4: amounts and foods swapped', () {
    final lines = [
      from('500 g Rinderhack', '400 g Hähnchenhack'),
      from('800 g Spitzkohl', '800 g Chinakohl'),
      caraway,
    ];
    expect(
      line(lines),
      '400 g Hähnchenhack statt 500 g Rinderhack · Chinakohl statt Spitzkohl',
    );
  });

  test('F4: 400 g Rinderhack for 4', () {
    final lines = [from('500 g Rinderhack', '400 g Rinderhack'), ...rest];
    expect(line(lines), 'Rinderhack 400 statt 500 g');
  });

  test('F4: for 6 with 800 g Rinderhack and without Kümmel', () {
    final lines = [
      from('500 g Rinderhack', '800 g Rinderhack'),
      from('800 g Spitzkohl', '1200 g Spitzkohl'),
    ];
    expect(
      line(lines, portions: 6),
      'Für 6 · Rinderhack 800 statt 750 g · ohne Kümmel',
    );
  });

  test('F4: for 6, every amount as the Original makes for 6', () {
    final lines = [
      from('500 g Rinderhack', '750 g Rinderhack'),
      from('800 g Spitzkohl', '1200 g Spitzkohl'),
      from('1 TL Kümmel', '1,5 TL Kümmel'),
    ];
    expect(line(lines, portions: 6), 'Für 6');
  });

  test('F4: 50 g Sahne added', () {
    final lines = [keep('500 g Rinderhack'), ...rest, added('50 g Sahne')];
    expect(line(lines), '+ Sahne');
  });

  for (final (amount, shown) in [
    ('520 g Rinderhack', 'Wie das Original'),
    ('455 g Rinderhack', 'Wie das Original'),
    ('450 g Rinderhack', 'Rinderhack 450 statt 500 g'),
    ('400 g Rinderhack', 'Rinderhack 400 statt 500 g'),
  ]) {
    test('F4: "Wie letztes Mal" with $amount (10 % tolerance)', () {
      final lines = [from('500 g Rinderhack', amount), ...rest];
      expect(line(lines, tolerance: 0.1), shown);
    });
  }

  test('F4: an own Fassung counts any amount that differs at all', () {
    final lines = [from('500 g Rinderhack', '520 g Rinderhack'), ...rest];
    expect(line(lines), 'Rinderhack 520 statt 500 g');
  });

  test('F4: only the steps changed', () {
    final lines = [keep('500 g Rinderhack'), ...rest];
    expect(line(lines, steps: ['Alles zusammen braten.']), 'Schritte geändert');
  });

  test('F4: one line swapped and the steps changed', () {
    final lines = [from('500 g Rinderhack', '500 g Hähnchenhack'), ...rest];
    expect(
      line(lines, steps: ['Alles zusammen braten.']),
      'Hähnchenhack statt Rinderhack · Schritte geändert',
    );
  });

  test('F4: nothing differs', () {
    final lines = [keep('500 g Rinderhack'), ...rest];
    expect(line(lines), 'Wie das Original');
  });

  test(
    'F4: the parts stand in the order of the Original, added at the end',
    () {
      final lines = [
        added('50 g Sahne'),
        from('800 g Spitzkohl', '800 g Chinakohl'),
        from('500 g Rinderhack', '400 g Rinderhack'),
      ];
      expect(
        line(lines),
        'Rinderhack 400 statt 500 g · Chinakohl statt Spitzkohl · '
        'ohne Kümmel · + Sahne',
      );
    },
  );

  test('F4: with many changes the line keeps every part and has no "…"', () {
    final lines = [
      from('500 g Rinderhack', '400 g Rinderhack'),
      from('800 g Spitzkohl', '1200 g Chinakohl'),
      added('50 g Sahne'),
      added('1 Zwiebel'),
    ];
    final text = line(lines, portions: 6, steps: ['Neu.']);
    expect(text.contains('…'), isFalse);
    expect(
      text,
      'Für 6 · Rinderhack 400 statt 750 g · Chinakohl statt Spitzkohl · '
      'ohne Kümmel · + Sahne · + Zwiebel · Schritte geändert',
    );
  });

  group('other ways a line can read', () {
    String of(List<RecipeDifferenceLine> lines, List<String> originals) =>
        recipeDifferenceText(
          differenceOf(lines, originalIngredients: originals),
          de,
        );

    test('F4: an amount that appears', () {
      expect(
        of([from('Salz', '1 Prise Salz')], ['Salz']),
        '1 Prise Salz statt Salz',
      );
    });

    test('F4: an amount that goes', () {
      expect(of([from('2 EL Öl', 'Öl')], ['2 EL Öl']), 'Öl statt 2 EL Öl');
    });

    test('F4: the same unit is said once', () {
      expect(
        of([from('1 TL Kümmel', '2 TL Kümmel')], ['1 TL Kümmel']),
        'Kümmel 2 statt 1 TL',
      );
    });

    test('F4: other units name both', () {
      expect(
        of([from('1 TL Kümmel', '1 EL Kümmel')], ['1 TL Kümmel']),
        'Kümmel 1 EL statt 1 TL',
      );
    });

    test('F4: rote Linsen to grüne Linsen is a swap', () {
      expect(
        of(
          [from('200 g rote Linsen', '200 g grüne Linsen')],
          ['200 g rote Linsen'],
        ),
        'grüne Linsen statt rote Linsen',
      );
    });

    test('F4: 1 Zwiebel to 2 Zwiebeln reads with both words', () {
      expect(
        of([from('1 Zwiebel', '2 Zwiebeln')], ['1 Zwiebel']),
        '2 Zwiebeln statt 1 Zwiebel',
      );
    });

    test('F4: a measure word in the text keeps its unit', () {
      expect(
        of(
          [from('1 gehäufter EL Mehl', '2 gehäufte EL Mehl')],
          ['1 gehäufter EL Mehl'],
        ),
        '2 gehäufte EL Mehl statt 1 gehäufter EL Mehl',
      );
    });

    test('F4: two lines from one Original line keep the version order', () {
      final tofu = from('500 g Rinderhack', '300 g Tofu');
      final seitan = from('500 g Rinderhack', '200 g Seitan');
      final rest = [keep('800 g Spitzkohl'), keep('1 TL Kümmel')];
      expect(
        recipeDifferenceText(differenceOf([tofu, seitan, ...rest]), de),
        '300 g Tofu statt 500 g Rinderhack · '
        '200 g Seitan statt 500 g Rinderhack',
      );
      expect(
        recipeDifferenceText(differenceOf([seitan, tofu, ...rest]), de),
        '200 g Seitan statt 500 g Rinderhack · '
        '300 g Tofu statt 500 g Rinderhack',
      );
    });
  });

  test('F4: English text is not empty and is not German', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final lines = [from('500 g Rinderhack', '400 g Rinderhack'), ...rest];
    final text = recipeDifferenceText(differenceOf(lines), en);
    expect(text, isNotEmpty);
    expect(text.contains('statt'), isFalse);
  });
}
