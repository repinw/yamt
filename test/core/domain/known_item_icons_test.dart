import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';

// The order of sources of #967 below the user's own choice: the icon the item
// stores, the icon of a same-named item of the household, the server's
// answer, else the letter.
void main() {
  const own = ItemIcon(name: 'kaese', generation: 1);
  const other = ItemIcon(name: 'butter', generation: 1);
  const answer = ItemIcon(name: 'joghurt', generation: 1);

  KnownItemIcons known() => KnownItemIcons()
      .reporting('vorrat', [(itemId: 'v1', name: 'Milch', icon: other)])
      .answered({KnownItemIcons.keyOf('Milch'): answer}, 1);

  test('the icon the item stores comes first', () {
    expect(known().shownIcon('Milch', own), 'kaese');
  });

  test('then the icon of a same-named item of the household', () {
    expect(known().shownIcon('Milch', null), 'butter');
    expect(known().ofName('Milch'), other);
  });

  test('then the answer of the server', () {
    final onlyAnswer = KnownItemIcons().answered({
      KnownItemIcons.keyOf('Milch'): answer,
    }, 1);

    expect(onlyAnswer.shownIcon('Milch', null), 'joghurt');
  });

  test('else the letter: nothing known gives null', () {
    expect(KnownItemIcons().shownIcon('Milch', null), isNull);
    expect(known().shownIcon('Brot', null), isNull);
  });

  test('"nothing fits" shows the letter, also from an older generation', () {
    final none = KnownItemIcons().answered({
      KnownItemIcons.keyOf('Pandanblatt'): const ItemIcon(
        name: null,
        generation: 1,
      ),
    }, 2);

    expect(none.shownIcon('Pandanblatt', null), isNull);
    expect(none.ofName('Pandanblatt')?.asksAgain(none.generation!), isTrue);
  });

  test('a stored "nothing fits" of the item does not hide a known icon', () {
    const none = ItemIcon(name: null, generation: 1);

    expect(known().shownIcon('Milch', none), 'butter');
  });

  test('same name ignores letter case and spaces at the ends', () {
    expect(known().shownIcon('  MILCH ', null), 'butter');
    expect(KnownItemIcons.keyOf(' Milch '), KnownItemIcons.keyOf('milch'));
  });

  test('reporting replaces what a feature reported before, not the others', () {
    final two = known().reporting('shopping', [
      (itemId: 's1', name: 'Brot', icon: own),
    ]);
    final replaced = two.reporting('vorrat', const []);

    expect(two.ofItem('v1'), other);
    expect(replaced.ofItem('v1'), isNull);
    expect(replaced.ofItem('s1'), own);
    expect(replaced.storedByName('Milch'), isNull);
  });

  group('storedWithIcon and the generation of "nothing fits"', () {
    Map<String, dynamic> stored(int generation) => {
      'name': 'Pandanblatt',
      'icon': {'name': null, 'generation': generation},
    };
    ItemIconToStore answer(String? name, int generation) => (
      name: 'Pandanblatt',
      icon: ItemIcon(name: name, generation: generation),
    );

    test('a "nothing fits" does not overwrite a stored "nothing fits" of a '
        'newer generation', () {
      expect(storedWithIcon(stored(5), answer(null, 4)), isNull);
    });

    test('a named icon, also of an older generation or a given one '
        '(generation 0), replaces a stored "nothing fits" of a newer '
        'generation', () {
      expect(storedWithIcon(stored(5), answer('gewuerz', 4))?['icon'], {
        'name': 'gewuerz',
        'generation': 4,
      });
      expect(storedWithIcon(stored(5), answer('gewuerz', 0))?['icon'], {
        'name': 'gewuerz',
        'generation': 0,
      });
    });

    test('a stored "nothing fits" of an older generation is replaced', () {
      expect(storedWithIcon(stored(3), answer(null, 4))?['icon'], {
        'name': null,
        'generation': 4,
      });
      expect(storedWithIcon(stored(3), answer('gewuerz', 4))?['icon'], {
        'name': 'gewuerz',
        'generation': 4,
      });
    });
  });

  group('a chosen icon without a drawing (G12)', () {
    final milch = KnownItemIcons.keyOf('Milch');

    test('falls to the next source: the icon the item stores', () {
      final icons = known()
          .choosing(household: {milch: 'verschwunden'})
          .drawing({'kaese', 'butter'});

      expect(icons.choiceFor('Milch'), isNull);
      expect(icons.shownIcon('Milch', own), 'kaese');
    });

    test('falls to the icon of a same-named item, then the answer', () {
      final icons = known()
          .choosing(household: {milch: 'verschwunden'})
          .drawing({'butter', 'joghurt'});

      expect(icons.shownIcon('Milch', null), 'butter');
      expect(
        KnownItemIcons()
            .answered({milch: answer}, 1)
            .choosing(household: {milch: 'verschwunden'})
            .drawing({'joghurt'})
            .shownIcon('Milch', null),
        'joghurt',
      );
    });

    test('a drawn choice still comes first', () {
      final icons = known().choosing(household: {milch: 'tomate'}).drawing({
        'tomate',
        'kaese',
      });

      expect(icons.shownIcon('Milch', own), 'tomate');
    });

    test('an undrawable private choice falls to the household one', () {
      final icons = KnownItemIcons()
          .choosing(
            household: {milch: 'butter'},
            private: {milch: 'verschwunden'},
          )
          .drawing({'butter'});

      expect(icons.choiceFor('Milch', isPrivate: true), 'butter');
    });

    test('a drawn private choice goes before the household one', () {
      final icons = KnownItemIcons()
          .choosing(household: {milch: 'butter'}, private: {milch: 'kaese'})
          .drawing({'butter', 'kaese'});

      expect(icons.choiceFor('Milch', isPrivate: true), 'kaese');
      expect(icons.choiceFor('Milch'), 'butter');
    });
  });
}
