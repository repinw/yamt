import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_step_sentence.dart';

CookSentencePart _plain(String text) => (text: text, marked: false);
CookSentencePart _marked(String text) => (text: text, marked: true);

void main() {
  test('puts the amount in front of the food the step names, as one marked '
      'part', () {
    expect(
      cookStepSentence('Zwiebel würfeln und braten.', [
        (mention: 'Zwiebel', amount: '1'),
      ]),
      [_marked('1 Zwiebel'), _plain(' würfeln und braten.')],
    );
  });

  test('marks several mentions in the order of the sentence, not of the '
      'mentions', () {
    expect(
      cookStepSentence('Zwiebel würfeln und mit Thunfisch verrühren.', [
        (mention: 'Thunfisch', amount: '1 Dose'),
        (mention: 'Zwiebel', amount: '1'),
      ]),
      [
        _marked('1 Zwiebel'),
        _plain(' würfeln und mit '),
        _marked('1 Dose Thunfisch'),
        _plain(' verrühren.'),
      ],
    );
  });

  test('a mention at the end leaves no empty part', () {
    expect(
      cookStepSentence('Alles mit Mayonnaise', [
        (mention: 'Mayonnaise', amount: '2 EL'),
      ]),
      [_plain('Alles mit '), _marked('2 EL Mayonnaise')],
    );
  });

  test('an empty mention changes nothing', () {
    expect(cookStepSentence('Alles verrühren.', [(mention: '', amount: '1')]), [
      _plain('Alles verrühren.'),
    ]);
  });

  test('a mention without an amount changes nothing', () {
    expect(
      cookStepSentence('Zwiebel würfeln.', [
        (mention: 'Zwiebel', amount: null),
        (mention: 'Zwiebel', amount: ''),
      ]),
      [_plain('Zwiebel würfeln.')],
    );
  });

  test('a mention that is not in the step changes nothing', () {
    expect(
      cookStepSentence('Zwiebel würfeln.', [(mention: 'Mais', amount: '1')]),
      [_plain('Zwiebel würfeln.')],
    );
  });

  test('a step that names none stays as it is', () {
    expect(cookStepSentence('Wasser aufsetzen.', const []), [
      _plain('Wasser aufsetzen.'),
    ]);
  });

  test('an empty step stays one empty part', () {
    expect(cookStepSentence('', const []), [_plain('')]);
  });

  test('a mention that lies where an earlier one stands changes nothing', () {
    expect(
      cookStepSentence('Mayonnaise unterrühren.', [
        (mention: 'Mayonnaise', amount: '2 EL'),
        (mention: 'Mayo', amount: '3 EL'),
      ]),
      [_marked('2 EL Mayonnaise'), _plain(' unterrühren.')],
    );
  });

  test('a repeated mention marks its first place, a second line with the '
      'same words takes the next place', () {
    expect(
      cookStepSentence('Zwiebel schneiden, Zwiebel braten.', [
        (mention: 'Zwiebel', amount: '1'),
        (mention: 'Zwiebel', amount: '2'),
      ]),
      [
        _marked('1 Zwiebel'),
        _plain(' schneiden, '),
        _marked('2 Zwiebel'),
        _plain(' braten.'),
      ],
    );
  });

  test('a repeated mention of one line marks only the first place', () {
    expect(
      cookStepSentence('Zwiebel schneiden, Zwiebel braten.', [
        (mention: 'Zwiebel', amount: '1'),
      ]),
      [_marked('1 Zwiebel'), _plain(' schneiden, Zwiebel braten.')],
    );
  });
}
