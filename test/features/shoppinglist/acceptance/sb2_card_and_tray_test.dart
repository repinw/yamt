// SB2 of lib/core/widgets/CRITERIA.md (#1021): the snack bar on the shopping
// list, whose tray is a list and not a button.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

final Finder _card = find.byType(AppSnackBarCard);

Future<void> _show(WidgetTester tester) async {
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
      .showAppSnackBar('Milch entfernt', onUndo: () async => true);
  await tester.pump();
  for (var i = 0; i < 6; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('SB2: over the tray the card leaves the input free', (
    tester,
  ) async {
    await pumpTrayPage(tester);
    await _show(tester);

    final card = tester.getRect(_card);
    expect(card.bottom, greaterThan(844 - 60), reason: 'at the bottom');
    expect(
      card.overlaps(tester.getRect(keyed('shopping_list_tray_input'))),
      isFalse,
    );
  });

  testWidgets('SB2: with the keyboard open the card stands above the tray', (
    tester,
  ) async {
    await pumpTrayPage(tester);
    await openTrayKeyboard(tester);
    await _show(tester);

    expect(tester.getRect(_card).bottom, lessThanOrEqualTo(trayTop(tester)));
  });
}
