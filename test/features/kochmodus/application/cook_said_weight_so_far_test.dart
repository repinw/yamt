import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_said_weight.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';

// K51 (and K13): the grams that a said weight adds to.
void main() {
  test('a weighed line counts what was weighed', () {
    expect(cookSaidWeightSoFar(textLine('a', '1 Zwiebel', weighed: 90)), 90);
  });

  test('a recipe line that was not weighed counts nothing so far', () {
    expect(cookSaidWeightSoFar(textLine('a', '200 g Reis')), 0);
  });

  test('a line said while cooking names its own weight', () {
    final line = textLine('a', '5 g Zimt', origin: CookLineOrigin.cooking);
    expect(cookSaidWeightSoFar(line), 5);
  });

  test('a said line weighed since counts the weighed grams', () {
    final line = textLine(
      'a',
      '5 g Zimt',
      origin: CookLineOrigin.cooking,
      weighed: 10,
    );
    expect(cookSaidWeightSoFar(line), 10);
  });

  test('a said line whose amount was set since counts that amount', () {
    final line = textLine(
      'a',
      '5 g Zimt',
      origin: CookLineOrigin.cooking,
      amount: 8,
    );
    expect(cookSaidWeightSoFar(line), 8);
  });

  test('a said line without a weight in its text counts nothing', () {
    final line = textLine('a', 'Zimt', origin: CookLineOrigin.cooking);
    expect(cookSaidWeightSoFar(line), 0);
  });
}
