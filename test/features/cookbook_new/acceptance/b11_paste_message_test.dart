// B11: the message after a paste that did not work does not show as done.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';

import 'acceptance_harness.dart';

/// Chooses "Liste einfügen" with [clipboard] on the clipboard.
Future<void> _paste(WidgetTester tester, String clipboard) async {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async => call.method == 'Clipboard.getData'
        ? <String, Object?>{'text': clipboard}
        : null,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  final app = await CookbookAcceptance.open();
  await app.start(tester);
  await app.openNewRecipeMenu(tester);
  await app.tapText(tester, 'Liste einfügen');
}

/// The symbol of the message that reads [message].
IconData _symbolOf(WidgetTester tester, String message) {
  final card = find.ancestor(
    of: find.text(message),
    matching: find.byType(AppSnackBarView),
  );
  expect(card, findsOneWidget, reason: 'Expected the message "$message".');
  return tester.widget<AppSnackBarView>(card).icon;
}

void main() {
  testWidgets('B11: an empty clipboard shows a notice, not a check', (
    tester,
  ) async {
    await _paste(tester, '');

    expect(
      _symbolOf(tester, 'In der Zwischenablage ist kein Text.'),
      Icons.info_outline_rounded,
    );
  });

  testWidgets('B11: a text that is too long shows a failure, not a check', (
    tester,
  ) async {
    await _paste(tester, 'Nudeln kochen und abgießen. ' * 2000);

    expect(
      _symbolOf(tester, 'Der Text ist zu lang. Füg nur das Rezept ein.'),
      Icons.error_outline_rounded,
    );
  });
}
