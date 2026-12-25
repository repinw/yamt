import 'package:flutter_test/flutter_test.dart';

import 'eat_dock_harness.dart';

// The fake memory of the eat page reads by the fingerprint of name and brand.
// A seed must hit the key that a page's food resolves to, else a test would
// fail for a false reason.

void main() {
  test('the seed key is the key of a Vorrat food', () {
    for (final item in [magerquark(), skyr(), milch(), eier()]) {
      final seed = ateBefore(item.name, brand: item.brand, amount: 1);
      expect(seed.fingerprint, item.resolvedFoodFingerprint, reason: item.name);
    }
    final branded = stockFood('Skyr Natur', brand: 'Milbona');
    expect(
      ateBefore('Skyr Natur', brand: 'Milbona', amount: 1).fingerprint,
      branded.resolvedFoodFingerprint,
    );
  });

  test('the same name with another brand is another key', () {
    expect(
      ateBefore('Skyr Natur', brand: 'Milbona', amount: 1).fingerprint,
      isNot(ateBefore('Skyr Natur', brand: 'Ehrmann', amount: 1).fingerprint),
    );
  });

  test('the memory keeps the last total and replaces a name', () async {
    final memory = EatMemory(
      before: [ateBefore('Apfel', amount: 180, portion: 'Klein')],
    );
    final set = await memory.readSuggestions(foodFingerprint: 'apfel');
    expect(set.personalSuggestion?.amount, 180);
    expect(set.personalSuggestion?.label, 'Klein');
  });
}
