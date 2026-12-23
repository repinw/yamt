import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';

// A no-break space, written out so the expectations show it.
const _nb = '\u00A0';

void main() {
  group('kochmodusNumberText puts a no-break space behind each number', () {
    test('in digits', () {
      expect(kochmodusNumberText('2 EL Öl'), '2${_nb}EL Öl');
      expect(kochmodusNumberText('2 Knoblauchzehen'), '2${_nb}Knoblauchzehen');
    });

    test('in a whole sentence, only behind the number', () {
      expect(
        kochmodusNumberText(
          'In einer Pfanne Öl erhitzen und 2 Knoblauchzehen anbraten.',
        ),
        'In einer Pfanne Öl erhitzen und 2${_nb}Knoblauchzehen anbraten.',
      );
    });

    test('a number that is no amount: a time, a stove level', () {
      expect(
        kochmodusNumberText('Nach 10 Minuten servieren.'),
        'Nach 10${_nb}Minuten servieren.',
      );
      expect(
        kochmodusNumberText('Auf Stufe 3 das Öl erhitzen.'),
        'Auf Stufe 3${_nb}das Öl erhitzen.',
      );
    });

    test('several numbers in one sentence', () {
      expect(
        kochmodusNumberText('2 TL Paprikapulver und 1 TL Kümmel einrühren.'),
        '2${_nb}TL Paprikapulver und 1${_nb}TL Kümmel einrühren.',
      );
    });

    test('as a fraction', () {
      expect(kochmodusNumberText('1/2 Zwiebel'), '1/2${_nb}Zwiebel');
      expect(kochmodusNumberText('½ TL Zimt'), '½${_nb}TL Zimt');
    });

    test('in a range', () {
      expect(kochmodusNumberText('2-3 EL Öl'), '2-3${_nb}EL Öl');
    });

    test('in brackets the bracket belongs to no word', () {
      expect(kochmodusNumberText('Öl (2 EL)'), 'Öl (2${_nb}EL)');
    });

    test('a number word gets no no-break space', () {
      expect(kochmodusNumberText('drei EL Öl'), 'drei EL Öl');
      expect(
        kochmodusNumberText('Zwei Eier verquirlen.'),
        'Zwei Eier verquirlen.',
      );
    });

    test('a word that is no number keeps its plain space', () {
      expect(
        kochmodusNumberText('frisch gehackte Petersilie'),
        'frisch gehackte Petersilie',
      );
    });

    test('a pair that does not fit the line keeps its plain space', () {
      expect(
        kochmodusNumberText(
          'und 2 Knoblauchzehen anbraten.',
          fits: (pair) => !pair.contains('Knoblauchzehen'),
        ),
        'und 2 Knoblauchzehen anbraten.',
      );
    });

    test('a pair that fits the line is joined', () {
      expect(
        kochmodusNumberText(
          'und 2 Knoblauchzehen anbraten.',
          fits: (_) => true,
        ),
        'und 2${_nb}Knoblauchzehen anbraten.',
      );
    });
  });
}
