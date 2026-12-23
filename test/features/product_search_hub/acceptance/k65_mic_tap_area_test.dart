// K65 (K49): the microphone of the search field takes a tap in 48 by 48, and
// the hint starts right after the back arrow as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'search_hub_scenario.dart';

const _micKey = Key('product_search_hub_voice_search_button');

void main() {
  setUpAll(loadAppFonts);

  searchTest('K65: a tap 23 dp beside, above or below the middle of the '
      'microphone starts the voice search', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      width: 384,
      theme: AppTheme.light(),
    );
    final back = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.arrow_back_rounded),
    );
    expect(
      tester.getTopLeft(find.text('Was hast du gegessen?')).dx,
      closeTo(back.right, 0.5),
      reason: 'the hint starts where it started',
    );

    for (final offset in const [
      Offset(-23, 0),
      Offset(23, 0),
      Offset(0, -23),
      Offset(0, 23),
    ]) {
      await tester.tapAt(tester.getCenter(find.byKey(_micKey)) + offset);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byIcon(Icons.mic_rounded),
        findsOneWidget,
        reason: 'listening after a tap at $offset',
      );
      await tester.tapAt(tester.getCenter(find.byKey(_micKey)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.mic_rounded), findsNothing);
    }
  });
}
