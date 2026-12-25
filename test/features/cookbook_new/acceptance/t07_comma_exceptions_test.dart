import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/ingredient_input_split.dart';

// T7 (changed 2026-12-25): which comma splits a typed or pasted line. A comma
// does not split when the part before it begins with an amount and names its
// food with a capital letter, and the part after it begins with a small
// letter; a comma inside brackets never splits; ";" always splits outside
// brackets. No list of words decides it: only the comma, the semicolon,
// brackets, digits on both sides of a comma, an amount at the start, and
// capital or small letters. One test per row of the table, through the public
// entry of the rule.

void main() {
  for (final (typed, lines) in const <(String, List<String>)>[
    (
      '300 g Paprikaschote(n), rote (klein geschnitten)',
      ['300 g Paprikaschote(n), rote (klein geschnitten)'],
    ),
    ('300 g Hack, 2 Zwiebeln', ['300 g Hack', '2 Zwiebeln']),
    ('300 g Hack, Zwiebeln, Salz', ['300 g Hack', 'Zwiebeln', 'Salz']),
    ('salz, pfeffer', ['salz', 'pfeffer']),
    ('Salz, pfeffer', ['Salz', 'pfeffer']),
    (
      '2 Eier, gekocht und geschält, 1 Zwiebel',
      ['2 Eier, gekocht und geschält', '1 Zwiebel'],
    ),
    ('300 g hack, zwiebeln', ['300 g hack', 'zwiebeln']),
    ('300 g Hack; zwiebeln', ['300 g Hack', 'zwiebeln']),
    (
      '1 Dose Tomaten (gehackt; geschält)',
      ['1 Dose Tomaten (gehackt; geschält)'],
    ),
  ]) {
    test('T7: "$typed" becomes ${lines.length} line(s): $lines', () {
      expect(splitIngredientInput(typed), lines);
    });
  }

  // The rows of the table before 2026-12-25 hold as they were.
  for (final (typed, lines) in const <(String, List<String>)>[
    (
      '200 g Nudeln, Dose Mais, 1 Zwiebel',
      ['200 g Nudeln', 'Dose Mais', '1 Zwiebel'],
    ),
    ('Nudeln, Mais; Thunfisch', ['Nudeln', 'Mais', 'Thunfisch']),
    ('0,5 l Milch', ['0,5 l Milch']),
    ('1,5 kg Mehl, 2 Eier', ['1,5 kg Mehl', '2 Eier']),
    ('Tomaten, gehackt', ['Tomaten', 'gehackt']),
    ('Salz. Pfeffer', ['Salz. Pfeffer']),
  ]) {
    test('T7: "$typed" still becomes $lines', () {
      expect(splitIngredientInput(typed), lines);
    });
  }

  test('T7: a comma in brackets never splits, a semicolon outside brackets '
      'always does', () {
    expect(splitIngredientInput('Tomaten (gehackt, geschält); Mais'), [
      'Tomaten (gehackt, geschält)',
      'Mais',
    ]);
  });
}
