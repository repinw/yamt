import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';

// F9: "Portionen" makes every amount grow or shrink with it, computed from the
// Original's line. The page needs one public entry that gives a line's text
// for a factor; it is the one the builder is asked to add.
void main() {
  final rows = <(String, String, double, String)>[
    ('4 to 6 portions', '500 g Rinderhack', 1.5, '750 g Rinderhack'),
    (
      'a changed amount, then 4 to 6',
      '400 g Rinderhack',
      1.5,
      '600 g Rinderhack',
    ),
    ('an added line, then 4 to 6', '50 g Sahne', 1.5, '75 g Sahne'),
    ('back to 4 portions', '500 g Rinderhack', 1, '500 g Rinderhack'),
    ('fewer portions', '800 g Spitzkohl', 0.5, '400 g Spitzkohl'),
  ];
  for (final (name, line, factor, expected) in rows) {
    test('F9: $name: "$line" x $factor reads "$expected"', () {
      expect(scaleRecipeLine(line, factor), expected);
    });
  }

  test('F9: a line without an amount stays as it is', () {
    expect(scaleRecipeLine('Salz', 1.5), 'Salz');
  });
}
