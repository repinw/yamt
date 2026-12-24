import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_said_weight.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';

// K51: which line a said weight is meant for, and whether the page must ask
// for its food first (`askGrams`).
void main() {
  CookSaidTarget said(String name, int grams, List<CookRunLine> lines) =>
      cookLineForSaid(
        weight: (grams: grams, name: name),
        count: null,
        lines: lines,
        items: const {},
        localeCode: 'de',
        stepLineIds: const {},
      );

  test('the one line of that name that counts lands the weight as it is', () {
    final line = textLine('a', '1 Prise Salz', settlement: assigned({'x': 1}));

    final target = said('Salz', 5, [line]);

    expect(target.line?.id, 'a');
    expect(target.askGrams, isNull);
  });

  test('an open line of that name counts too: no question', () {
    final target = said('Salz', 5, [textLine('a', '1 Prise Salz')]);

    expect(target.line?.id, 'a');
    expect(target.askGrams, isNull);
  });

  test('a line of that name that does not count asks for its food, with the '
      'said grams', () {
    final target = said('Salz', 5, [
      textLine('a', '1 Prise Salz', settlement: const LineIgnored()),
    ]);

    expect(target.line?.id, 'a');
    expect(target.askGrams, 5);
  });

  test('two lines of that name ask nothing and name no line by name', () {
    final target = said('Salz', 5, [
      textLine('a', '1 Prise Salz', settlement: const LineIgnored()),
      textLine('b', '1 TL Salz', settlement: const LineIgnored()),
    ]);

    expect(target.askGrams, isNull);
  });

  test('a line on the shopping list is not asked for', () {
    final target = said('Salz', 5, [
      textLine('a', '1 Prise Salz', settlement: const LineShopping()),
    ]);

    expect(target.askGrams, isNull);
  });

  test('no line of that name: a new line, nothing asked', () {
    final target = said('Zimt', 5, [
      textLine('a', '1 Prise Salz', settlement: const LineIgnored()),
    ]);

    expect(target.line, isNull);
    expect(target.askGrams, isNull);
  });

  test('a similar name is not the name: "Meersalz" is not "Salz"', () {
    final target = said('Salz', 5, [
      textLine('a', '1 TL Meersalz', settlement: const LineIgnored()),
    ]);

    expect(target.askGrams, isNull);
  });
}
