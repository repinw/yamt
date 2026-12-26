// K82: the bracket at the end of a food name stands below the name, small and
// grey; `splitLineNote` splits it off.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/domain/line_note.dart';

void main() {
  // (the food name, the name that stays, the note)
  const table = <(String, String, String?)>[
    (
      'Lauch (in feine Streifen geschnitten)',
      'Lauch',
      'in feine Streifen geschnitten',
    ),
    (
      'Paprikaschote(n), rote (klein gewürfelt)',
      'Paprikaschote(n), rote',
      'klein gewürfelt',
    ),
    ('Petersilie (frische, gehackt)', 'Petersilie', 'frische, gehackt'),
    ('Paprikaschote(n)', 'Paprikaschote(n)', null),
    (
      'Tomaten (geschält) aus der Dose',
      'Tomaten (geschält) aus der Dose',
      null,
    ),
    ('Crème fraîche', 'Crème fraîche', null),
    ('Zwiebel ()', 'Zwiebel ()', null),
  ];
  for (final (food, name, note) in table) {
    final noteText = note == null ? 'no note' : 'the note "$note"';
    test('K82: "$food" gives the name "$name" and $noteText', () {
      final split = splitLineNote(food);

      expect(split.name, name);
      expect(split.note, note);
    });
  }
}
