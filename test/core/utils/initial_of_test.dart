import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/initial_of.dart';

void main() {
  group('capitalizeFirst', () {
    test('upper-cases the first letter', () {
      expect(capitalizeFirst('pfannkuchen'), 'Pfannkuchen');
    });

    test('keeps one accent on a decomposed first letter', () {
      expect(capitalizeFirst('éclair'), 'Éclair');
    });

    test('returns an empty word unchanged', () {
      expect(capitalizeFirst(''), '');
    });
  });

  group('initialOf', () {
    test('takes the whole first grapheme', () {
      expect(initialOf(' éclair'), 'É');
    });
  });
}
