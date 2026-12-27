import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/home/presentation/widgets/inventory_add_actions.dart';

import 'action_panel_harness.dart';

/// Expects [rows] to stand one below the other, the first at the top.
void _expectFromTopToBottom(WidgetTester tester, Map<String, Finder> rows) {
  for (final MapEntry(key: name, value: row) in rows.entries) {
    expect(row, findsOneWidget, reason: name);
  }
  final byHeight = rows.keys.toList()
    ..sort(
      (a, b) => tester
          .getTopLeft(rows[a]!)
          .dy
          .compareTo(tester.getTopLeft(rows[b]!).dy),
    );
  expect(byHeight, rows.keys.toList());
}

void main() {
  for (final camera in [true, false]) {
    final device = camera ? 'with a camera' : 'without a camera';
    testWidgets('K23: the add menu is ordered like "Essen", $device', (
      tester,
    ) async {
      await openActionPanel(tester, HomeTabPanel.vorrat, camera: camera);

      final photo = find.byKey(InventoryAddActionKeys.receiptPhoto);
      if (!camera) {
        expect(photo, findsNothing);
      }
      _expectFromTopToBottom(tester, {
        'Bon': find.text('Bon'),
        if (camera) 'Bon fotografieren': photo,
        'Bild/PDF hochladen': find.byKey(InventoryAddActionKeys.receiptUpload),
        'Hinzufügen': find.text('Hinzufügen'),
        'Barcode': find.byKey(InventoryAddActionKeys.barcode),
        'Erstellen': find.byKey(InventoryAddActionKeys.create),
        'KI-Vorschlag': find.byKey(InventoryAddActionKeys.ai),
        'Suche': find.byKey(InventoryAddActionKeys.manualSearch),
      });
    });
  }
}
