import 'package:flutter_test/flutter_test.dart';

import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import '../../home/acceptance/action_panel_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final scale in plainWordsTextScales) {
    testWidgets('K54: "Mit KI schätzen" in the Essen menu fits on a 360 dp '
        'phone at text size $scale', (tester) async {
      usePhone360(tester, scale);
      await openActionPanel(
        tester,
        HomeTabPanel.tagebuch,
        theme: AppTheme.light(),
      );
      usePhone360(tester, scale);
      await tester.pump(const Duration(milliseconds: 300));

      expectTextWhole(tester, find.text('Mit KI schätzen'));
    });
  }
}
