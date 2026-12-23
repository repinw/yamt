import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_names.dart';

String _label(int n) => 'Fassung $n';

const _reserved = ['Original', 'Wie letztes Mal'];

void main() {
  // F11: the field starts with "Fassung N", N the smallest number above the
  // count of own Fassungen that no Fassung of the recipe uses as "Fassung N".
  group('F11: the name the field starts with', () {
    final rows = <(String, List<String>, String)>[
      ('none', const [], 'Fassung 1'),
      ('"Mit Hähnchenhack"', const ['Mit Hähnchenhack'], 'Fassung 2'),
      (
        '"Fassung 2" after "Fassung 1" was deleted',
        const ['Fassung 2'],
        'Fassung 3',
      ),
      (
        '"Mit Hähnchenhack" edited by "ändern" (still one own Fassung)',
        const ['Mit Hähnchenhack'],
        'Fassung 2',
      ),
      (
        'two own, one called "Fassung 3"',
        const ['Mit Hähnchenhack', 'Fassung 3'],
        'Fassung 4',
      ),
    ];
    for (final (name, names, start) in rows) {
      test('F11: $name -> $start', () {
        expect(nextRecipeVersionName(names, _label), start);
      });
    }

    test('F11: the label gives the words of the name', () {
      expect(
        nextRecipeVersionName(const [], (n) => 'Version #$n'),
        'Version #1',
      );
    });
  });

  group('F11: a name that a Fassung already has', () {
    const names = ['Mit Hähnchenhack', 'Fassung 2'];

    bool taken(String name, {String? except}) => recipeVersionNameTaken(
      name,
      names,
      reserved: _reserved,
      except: except,
    );

    test('F11: "Mit Hähnchenhack" is taken', () {
      expect(taken('Mit Hähnchenhack'), isTrue);
    });
    test('F11: other letter case and a space around it is taken', () {
      expect(taken('mit hähnchenhack '), isTrue);
    });
    test('F11: "Original" is taken', () {
      expect(taken('Original'), isTrue);
    });
    test('F11: "Wie letztes Mal" is taken', () {
      expect(taken('Wie letztes Mal'), isTrue);
    });
    test('F11: "Mit Chinakohl" is free', () {
      expect(taken('Mit Chinakohl'), isFalse);
    });
    test('F11: "Fassung 3" is free', () {
      expect(taken('Fassung 3'), isFalse);
    });
    test('F11: the Fassung that is changed does not block its own name', () {
      expect(taken('Mit Hähnchenhack', except: 'Mit Hähnchenhack'), isFalse);
    });
    test('F11: ... also in another letter case', () {
      expect(taken(' mit hähnchenhack', except: 'Mit Hähnchenhack'), isFalse);
    });
    test('F11: ... but not the name of another Fassung', () {
      expect(taken('Fassung 2', except: 'Mit Hähnchenhack'), isTrue);
    });
  });
}
