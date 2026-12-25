// F11: the name of a Fassung: the field starts with "Fassung N", an empty
// name falls back to it, a name in use is refused, and "ändern" keeps or
// renames the own Fassung.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';

import 'edit_harness.dart';

void main() {
  const inUse = 'Diesen Namen hat schon eine Fassung.';
  const ownButton = '„Mit Hähnchenhack“ ändern';

  Future<EditApp> sheet(
    WidgetTester tester, {
    List<RecipeVersion> versions = const [],
    String? choose,
  }) async {
    final edit = await openEditor(tester, versions: versions, choose: choose);
    await edit.setAmount(1, '700');
    await edit.next();
    return edit;
  }

  for (final (own, edited, start) in <(List<String>, String?, String)>[
    (const [], null, 'Fassung 1'),
    (const ['Mit Hähnchenhack'], null, 'Fassung 2'),
    (const ['Fassung 2'], null, 'Fassung 3'),
    (const ['Mit Hähnchenhack'], 'v-0', 'Fassung 2'),
  ]) {
    testWidgets('F11: own ${own.isEmpty ? 'none' : own}, edited '
        '${edited == null ? 'Original' : 'the Fassung'}: the field starts '
        'with "$start"', (tester) async {
      final edit = await sheet(
        tester,
        versions: [
          for (final (i, name) in own.indexed)
            haehnchen(id: 'v-$i', name: name),
        ],
        choose: edited,
      );

      expect(edit.saveName, start);
    });
  }

  for (final (typed, saved) in [
    ('Mit Chinakohl', 'Mit Chinakohl'),
    ('', 'Fassung 2'),
    ('   ', 'Fassung 2'),
    ('Fassung 2', 'Fassung 2'),
  ]) {
    testWidgets('F11: "$typed" with "Als neue Fassung" saves as "$saved"', (
      tester,
    ) async {
      final edit = await sheet(tester, versions: [haehnchen()]);

      await edit.typeSaveName(typed);
      await edit.tapLabel('Als neue Fassung');

      final names = (await edit.stored()).map((v) => v.name);
      expect(names, containsAll(['Mit Hähnchenhack', saved]));
      expect(names, hasLength(2));
    });
  }

  for (final typed in [
    'Mit Hähnchenhack',
    'mit hähnchenhack ',
    'Original',
    'Wie letztes Mal',
  ]) {
    testWidgets('F11: "$typed" is in use: nothing is saved, the sheet says '
        'so under the field', (tester) async {
      final edit = await sheet(tester, versions: [haehnchen()]);

      await edit.typeSaveName(typed);
      await edit.tapLabel('Als neue Fassung');

      expect(txt(inUse), findsOneWidget);
      expect(edit.saveSheet, findsOneWidget);
      expect(await edit.stored(), hasLength(1));
      expect(edit.open, findsOneWidget);
    });
  }

  for (final typed in ['Fassung 2', '']) {
    testWidgets('F11: "„ändern“" with "$typed" keeps the name "Mit '
        'Hähnchenhack"', (tester) async {
      final edit = await sheet(
        tester,
        versions: [haehnchen()],
        choose: 'v-haehnchen',
      );

      await edit.typeSaveName(typed);
      await edit.tapLabel(ownButton);

      final stored = await edit.stored();
      expect(stored.single.name, 'Mit Hähnchenhack');
      expect(stored.single.ingredients[1], startsWith('700 g'));
    });
  }

  testWidgets('F11: "ändern" with "Hähnchen-Pfanne" renames the Fassung', (
    tester,
  ) async {
    final edit = await sheet(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );

    await edit.typeSaveName('Hähnchen-Pfanne');
    await edit.tapLabel(ownButton);

    final stored = await edit.stored();
    expect(stored.single.id, 'v-haehnchen');
    expect(stored.single.name, 'Hähnchen-Pfanne');
    expect(
      txt('Hähnchen-Pfanne', within: find.byKey(key('recipe-version'))),
      findsOneWidget,
    );
  });
}
