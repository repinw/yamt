import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/syllable_splitter.dart';

double _byLetters(String text) => text.length.toDouble();

void main() {
  group('partsOf', () {
    test('breaks at an odd level inside the pattern', () {
      final splitter = SyllableSplitter('del1s');

      expect(splitter.partsOf('Nudelsuppe'), ['Nudel', 'suppe']);
    });

    test('reads a level at the end of the pattern', () {
      final splitter = SyllableSplitter('nudel1');

      expect(splitter.partsOf('Nudelsuppe'), ['Nudel', 'suppe']);
    });

    test('reads a level at the start of the pattern', () {
      final splitter = SyllableSplitter('1suppe');

      expect(splitter.partsOf('Nudelsuppe'), ['Nudel', 'suppe']);
    });

    test('an even level forbids the break that an odd one allows', () {
      final splitter = SyllableSplitter('del1s del2s');

      expect(splitter.partsOf('Nudelsuppe'), ['Nudelsuppe']);
    });

    test('the highest level at a place wins, in whatever order the patterns '
        'come', () {
      expect(SyllableSplitter('del1s l2s').partsOf('Nudelsuppe'), [
        'Nudelsuppe',
      ]);
      expect(SyllableSplitter('l2s del3s').partsOf('Nudelsuppe'), [
        'Nudel',
        'suppe',
      ]);
    });

    test('patterns are separated by any white space', () {
      final splitter = SyllableSplitter('  del1s\n\tfel1s  ');

      expect(splitter.partsOf('Nudelsuppe'), ['Nudel', 'suppe']);
      expect(splitter.partsOf('Kartoffelsalat'), ['Kartoffel', 'salat']);
    });

    test('a pattern at the start of a word is marked with a dot', () {
      final splitter = SyllableSplitter('.nu1del');

      expect(splitter.partsOf('Nudelsuppe'), [
        'Nudelsuppe',
      ], reason: 'too short');
      expect(SyllableSplitter('.nud1el').partsOf('Nudelsuppe'), [
        'Nud',
        'elsuppe',
      ]);
      expect(SyllableSplitter('.nud1el').partsOf('Hannudelsuppe'), [
        'Hannudelsuppe',
      ], reason: 'the pattern needs the start of the word');
    });

    test('no pattern matches: the word stays whole', () {
      final splitter = SyllableSplitter('del1s');

      expect(splitter.partsOf('Kartoffel'), ['Kartoffel']);
    });

    test('keeps the case of the word, and matches without regard to it', () {
      final splitter = SyllableSplitter('del1s');

      expect(splitter.partsOf('NUDELSUPPE'), ['NUDEL', 'SUPPE']);
      expect(splitter.partsOf('nudelsuppe'), ['nudel', 'suppe']);
    });

    test('a word of under six letters never breaks, one of six breaks only '
        'in the middle', () {
      final splitter = SyllableSplitter(
        '1a 1b 1c 1d 1e 1f 1g 1h 1i 1k 1l 1m 1n 1o 1p 1r 1s 1t',
      );

      expect(splitter.partsOf('Brot'), ['Brot']);
      expect(splitter.partsOf('Reis'), ['Reis']);
      expect(splitter.partsOf('Milch'), ['Milch']);
      expect(splitter.partsOf('Kaffee'), ['Kaf', 'fee']);
    });

    test('a break needs three letters before it and three after it', () {
      expect(SyllableSplitter('a1b').partsOf('Xabcxxx'), ['Xabcxxx']);
      expect(SyllableSplitter('ab1c').partsOf('Xabcxxx'), ['Xab', 'cxxx']);
      expect(SyllableSplitter('xab1c').partsOf('Xxabcx'), ['Xxabcx']);
      expect(SyllableSplitter('xab1c').partsOf('Xxabcxxx'), ['Xxab', 'cxxx']);
    });

    test('breaks after a hyphen that is in the word, whatever the patterns '
        'say', () {
      final splitter = SyllableSplitter('del1s');

      expect(splitter.partsOf('Käse-Sahne-Torte'), [
        'Käse-',
        'Sahne-',
        'Torte',
      ]);
      expect(splitter.partsOf('A-B'), ['A-', 'B']);
    });

    test('a pattern still breaks the parts between hyphens', () {
      final splitter = SyllableSplitter('del1s');

      expect(splitter.partsOf('Rote-Nudelsuppe'), ['Rote-', 'Nudel', 'suppe']);
    });

    test('without patterns every word stays whole', () {
      expect(SyllableSplitter('').partsOf('Nudelsuppe'), ['Nudelsuppe']);
    });

    test('answers the same for the same word', () {
      final splitter = SyllableSplitter('del1s');

      expect(splitter.partsOf('Nudelsuppe'), splitter.partsOf('Nudelsuppe'));
    });
  });

  group('oneLineOf', () {
    String line(String text, double width) =>
        SyllableSplitter('del1s')
            .oneLineOf(text, width: width, measure: _byLetters);

    test('a text that fits stays whole', () {
      expect(line('Mestemacher', 11), 'Mestemacher');
    });

    test('a text too long is cut inside its word, with "…"', () {
      expect(line('Mestemacher', 8), 'Mestema…');
    });

    test('no punctuation stands right before the "…" (K104)', () {
      expect(line('Paprikaschote(n), rote', 18), 'Paprikaschote(n)…');
    });
  });

  group('linesOf', () {
    final splitter = SyllableSplitter('del1s');

    List<String> lines(String name, double width) =>
        splitter.linesOf(name, width: width, measure: _byLetters);

    test('a name that fits is one line', () {
      expect(lines('Nudelsuppe', 10), ['Nudelsuppe']);
      expect(lines('Rote Bete', 20), ['Rote Bete']);
    });

    test('a word that does not fit breaks at a syllable with a hyphen', () {
      expect(lines('Nudelsuppe', 6), ['Nudel-', 'suppe']);
    });

    test('a word that fits on a line of its own moves down whole', () {
      expect(lines('Rote Nudelsuppe', 10), ['Rote', 'Nudelsuppe']);
    });

    test('a break at a hyphen of the word shows no second hyphen', () {
      expect(lines('Käse-Sahne', 6), ['Käse-', 'Sahne']);
    });

    test('a name of more than two lines ends the second in an ellipsis', () {
      expect(lines('Nudelsuppe Nudelsuppe Nudelsuppe', 6), [
        'Nudel-',
        'suppe…',
      ]);
    });

    test('the ellipsis cuts letters until it fits', () {
      final result = splitter.linesOf(
        'Nudelsuppe Nudelsuppe Nudelsuppe',
        width: 4,
        measure: _byLetters,
      );

      expect(result, hasLength(2));
      expect(result.last, endsWith('…'));
      expect(_byLetters(result.last), lessThanOrEqualTo(4));
    });

    test('a lone dash between two words is never a line of its own: no line '
        'is only a dash or only an ellipsis (K104)', () {
      // "Eiweißbrot" fits on a line (10 letters), "Eiweißbrot -" does not.
      final result = splitter.linesOf(
        'Eiweißbrot - Proteinkorn mit Leinsamen',
        width: 11,
        measure: _byLetters,
      );

      expect(result, hasLength(2), reason: '$result');
      for (final line in result) {
        expect(
          line.replaceAll(RegExp(r'[…\-\s]'), ''),
          isNotEmpty,
          reason: 'a line with only a dash or only "…" is a fault: $result',
        );
      }
    });

    test('the real name "Paprikaschote(n), rote (klein gewürfelt)" ends in '
        '"schote(n)…", not "schote(n),…" (K104)', () {
      final result = SyllableSplitter('ka1sch').linesOf(
        'Paprikaschote(n), rote (klein gewürfelt)',
        width: 11,
        measure: _byLetters,
      );

      expect(result, ['Paprika-', 'schote(n)…']);
    });

    group('what stands right before the ellipsis (K104)', () {
      // Width 9: "Bbbbbbb" plus one mark and "…" fit on the line, so without
      // the rule the mark would stand right before the "…".
      List<String> cutAfter(String second) =>
          SyllableSplitter('del1s')
              .linesOf('Aaaaaaa $second Cc', width: 9, measure: _byLetters);

      for (final (second, shown) in [
        ('Bbbbbbb,', 'Bbbbbbb…'),
        ('Bbbbbbb:', 'Bbbbbbb…'),
        ('Bbbbbbb;', 'Bbbbbbb…'),
        ('Bbbbbbb(', 'Bbbbbbb…'),
        ('Bbbbbbb–', 'Bbbbbbb…'),
        ('Bbbbbbb-cc', 'Bbbbbbb…'),
      ]) {
        test('"$second" is cut to "$shown"', () {
          expect(cutAfter(second), ['Aaaaaaa', shown]);
        });
      }

      for (final (second, shown) in [
        ('Bbbbbbb)', 'Bbbbbbb)…'),
        ('Bbbbbbb1', 'Bbbbbbb1…'),
        ('Bbbbbbbb', 'Bbbbbbbb…'),
      ]) {
        test('"$second" keeps its last mark: "$shown"', () {
          expect(cutAfter(second), ['Aaaaaaa', shown]);
        });
      }
    });

    test('extra spaces around and between words do not matter', () {
      expect(lines('  Rote   Bete ', 20), ['Rote Bete']);
    });
  });
}
