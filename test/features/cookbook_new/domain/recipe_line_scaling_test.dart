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
    ('an amount said as a word', 'zwei Zwiebeln', 2, '4 Zwiebeln'),
    ('packs with their weight', '2 Dosen (800 g)', 2, '4 Dosen (1600 g)'),
    ('a mixed fraction', '1 1/2 TL Salz', 2, '3 TL Salz'),
    ('a range grows at both ends', '2-3 Eier', 2, '4-6 Eier'),
    ('a range at 1,5', '2-3 Eier', 1.5, '3-4,5 Eier'),
    ('three decimals are kilos', '1,250 kg Mehl', 2, '2,5 kg Mehl'),
    ('a range of weights', '200-300 g Mehl', 1.5, '300-450 g Mehl'),
    ('a pinch stays', '1 Prise Salz', 2, '1 Prise Salz'),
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
