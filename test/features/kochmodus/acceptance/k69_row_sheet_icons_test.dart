// K69 (Look): in the sheet of a row every action has its icon in front, the
// icons are decoration, and large text overflows nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'vorbereiten_harness.dart';

const Map<String, (String, IconData)> _icons = {
  'Menge ändern': ('amount', Icons.edit_rounded),
  'Austauschen': ('swap', Icons.swap_horiz_rounded),
  'Auswahl zurücknehmen': ('unpick', Icons.undo_rounded),
  'Kaufen': ('shop', Icons.shopping_cart_rounded),
  'Nicht wiegen': ('notWeigh', Icons.scale_rounded),
  'Weglassen': ('ignore', Icons.close_rounded),
};

Finder _action(String name) =>
    find.byKey(ValueKey<String>('kochmodus-row-$name'));

// A picked line with a changed amount offers all six actions.
// A picked line with a changed amount offers all six actions.
Future<Vorbereiten> _openSheet(WidgetTester tester) async {
  final v = await Vorbereiten.open(
    tester,
    run: vorbereitenRun([
      pickedLine('l', '500 g Rinderhack', 'hack', 400, own: 400),
    ]),
    stock: [food('hack', 'Rinderhack', 1000)],
  );
  await v.tapRow('l');
  await tester.pumpAndSettle();
  return v;
}

void main() {
  testWidgets('K69: every action has its icon in front of its text', (
    tester,
  ) async {
    await _openSheet(tester);

    for (final MapEntry(key: text, value: (name, icon)) in _icons.entries) {
      final found = find.descendant(
        of: _action(name),
        matching: find.byType(Icon),
      );
      expect(found, findsOneWidget, reason: 'the icon of "$text"');
      expect(tester.widget<Icon>(found).icon, icon, reason: text);
      expect(
        tester.getTopRight(found).dx,
        lessThanOrEqualTo(tester.getTopLeft(find.text(text)).dx),
        reason: 'the icon stands left of "$text"',
      );
    }
  });

  testWidgets('K69: a screen reader reads only the texts of an action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openSheet(tester);

    for (final (name, _) in _icons.values) {
      final texts = tester.widgetList<Text>(
        find.descendant(of: _action(name), matching: find.byType(Text)),
      );
      expect(
        find.descendant(of: _action(name), matching: find.byType(Icon)),
        findsOneWidget,
        reason: name,
      );
      expect(
        tester.getSemantics(_action(name)).label,
        texts.map((text) => text.data).join('\n'),
        reason: name,
      );
    }
    semantics.dispose();
  });

  testWidgets('K69: text size 2.0 on a narrow phone overflows nothing', (
    tester,
  ) async {
    final v = await _openSheet(tester);
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpAndSettle();
    expect(tester.getSize(v.sheet).width, 320);
    expect(MediaQuery.textScalerOf(tester.element(v.sheet)).scale(10), 20);

    for (final MapEntry(key: text, value: (name, _)) in _icons.entries) {
      await tester.ensureVisible(_action(name));
      await tester.pumpAndSettle();
      expect(find.text(text).hitTestable(), findsOneWidget, reason: text);
      expect(
        find.descendant(of: _action(name), matching: find.byType(Icon)),
        findsOneWidget,
        reason: text,
      );
    }
    expect(tester.takeException(), isNull);
  });
}
