// Source: F9 of lib/core/theme/CRITERIA.md: also in "Welches nimmst du?" (P13)
// the message about the microphone stands in the sheet, not hidden behind it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';

import 'p13_pick_harness.dart';

void main() {
  testWidgets('F9: the microphone is not allowed: the message stands under '
      'the field inside the pick sheet', (tester) async {
    final w = await PickWindow.open(tester, run: oneLine('400 g Hack'));
    await w.tapCard('Hab ich');
    w.harness.voice.failure = VoiceSearchFailure.permissionDenied;

    await tester.tap(
      find.descendant(
        of: w.sheet,
        matching: find.byKey(
          const Key('product_search_hub_voice_search_button'),
        ),
      ),
    );
    await w.harness.idle(tester);

    final message = find.descendant(
      of: w.sheet,
      matching: find.textContaining('Mikrofonzugriff'),
    );
    expect(message, findsOneWidget);
    expect(
      tester.getRect(message).top,
      greaterThanOrEqualTo(tester.getRect(w.field).bottom - 1),
    );

    // Allowed now: listening again takes the old message away.
    w.harness.voice.failure = null;
    await tester.tap(
      find.descendant(
        of: w.sheet,
        matching: find.byKey(
          const Key('product_search_hub_voice_search_button'),
        ),
      ),
    );
    await w.harness.idle(tester);
    expect(w.harness.voice.isListening, isTrue);
    expect(message, findsNothing);
  });
}
