// K73 (Look): "Verwerfen" in the menu has the trash icon in front of it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_discard_menu.dart';

import 'vorbereiten_harness.dart';

void main() {
  testWidgets('K73: "Verwerfen" has the trash icon in front of it, and a '
      'screen reader reads only the word', (tester) async {
    final semantics = tester.ensureSemantics();
    final v = await Vorbereiten.open(
      tester,
      run: vorbereitenRun([pickedLine('l', '400 g Hack', 'hack', 400)]),
      stock: [food('hack', 'Hack', 500)],
    );
    await v.tap(find.byKey(KochmodusDiscardMenu.menuKey));
    await tester.pumpAndSettle();

    final item = find.byKey(KochmodusDiscardMenu.discardKey);
    final icon = find.descendant(of: item, matching: find.byType(Icon));
    expect(icon, findsOneWidget);
    expect(tester.widget<Icon>(icon).icon, Icons.delete_outline_rounded);
    expect(
      tester.getTopRight(icon).dx,
      lessThanOrEqualTo(tester.getTopLeft(find.text('Verwerfen')).dx),
    );
    expect(find.bySemanticsLabel('Verwerfen'), findsOneWidget);
    semantics.dispose();
  });
}
