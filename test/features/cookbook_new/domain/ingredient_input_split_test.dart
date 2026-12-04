import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/ingredient_input_split.dart';

void main() {
  group('splitIngredientInput', () {
    const rows = <(String, String, List<String>)>[
      (
        'a comma splits',
        '200 g Nudeln, 1 Dose Mais',
        ['200 g Nudeln', '1 Dose Mais'],
      ),
      (
        'a semicolon splits',
        '200 g Nudeln; 1 Dose Mais',
        ['200 g Nudeln', '1 Dose Mais'],
      ),
      (
        'a comma between digits is a decimal comma',
        '0,5 l Milch',
        ['0,5 l Milch'],
      ),
      (
        'a comma after a digit and before a letter splits',
        '2, Salz',
        ['2', 'Salz'],
      ),
      (
        'a comma after a letter and before a digit splits',
        'Salz,2',
        ['Salz', '2'],
      ),
      ('a period does not split', '1. Zwiebel', ['1. Zwiebel']),
      (
        'a period inside a number does not split',
        '0.5 l Milch',
        ['0.5 l Milch'],
      ),
      (
        'a decimal comma and a split together',
        '0,5 l Milch, 200 g Mehl',
        ['0,5 l Milch', '200 g Mehl'],
      ),
      ('empty parts are left out', 'Salz,, ;Pfeffer, ', ['Salz', 'Pfeffer']),
      ('a blank text gives nothing', '   ', <String>[]),
    ];
    for (final (name, input, lines) in rows) {
      test(name, () => expect(splitIngredientInput(input), lines));
    }

    test('every line is trimmed', () {
      expect(splitIngredientInput('  Salz  ;  Pfeffer  '), ['Salz', 'Pfeffer']);
    });
  });
}
