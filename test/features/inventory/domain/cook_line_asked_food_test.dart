import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';

// Core widgets G3 / E58: a recipe line sends its food without any number and
// without a unit directly after a number; the rest is asked.
void main() {
  group('cookLineAskedFood', () {
    test('"500 g Weizenmehl Type 405" asks "Weizenmehl Type"', () {
      expect(cookLineAskedFood('500 g Weizenmehl Type 405'), 'Weizenmehl Type');
    });

    test('"ca. 500 g Hackfleisch" asks "ca. Hackfleisch"', () {
      expect(cookLineAskedFood('ca. 500 g Hackfleisch'), 'ca. Hackfleisch');
    });

    test('"200 g" has no food and asks nothing', () {
      expect(cookLineAskedFood('200 g'), isEmpty);
    });

    // The exact words of these are not set by the criterion; what it sets is
    // that the food stays and no number or fraction leaves the phone.
    const lines = {
      '1-2 Zwiebeln': 'Zwiebeln',
      '½ Zitrone': 'Zitrone',
      'Milch 3,5 %': 'Milch',
      '500 g Weizenmehl Type 405': 'Weizenmehl',
      'ca. 500 g Hackfleisch': 'Hackfleisch',
      '4 Eier': 'Eier',
      '2 EL Olivenöl': 'Olivenöl',
    };
    for (final MapEntry(key: line, value: food) in lines.entries) {
      test(
        '"$line" asks a name with "$food" and no digit or fraction sign',
        () {
          final asked = cookLineAskedFood(line);

          expect(asked, contains(food));
          expect(asked, isNot(matches(RegExp(r'[\d¼½¾⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞]'))));
        },
      );
    }

    test('a line without a number is asked as its food phrase', () {
      expect(cookLineAskedFood('rote Paprika'), 'rote Paprika');
      expect(cookLineAskedFood('1 rote Paprika'), 'rote Paprika');
    });
  });
}
