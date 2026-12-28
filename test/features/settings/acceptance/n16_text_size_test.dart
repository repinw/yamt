// N16 (Look) of lib/features/settings/CRITERIA.md (#1064): large text. The
// sheet opens through its real entry on a 360 wide screen; at three text
// sizes and in two languages nothing may overflow or be cut.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet.dart';

import 'macro_goals_harness.dart';

void main() {
  for (final locale in const [Locale('de'), Locale('en')]) {
    for (final scale in const [1.0, 1.3, 2.0]) {
      testWidgets('N16: ${locale.languageCode}, text size $scale: nothing in '
          'the sheet overflows or is cut', (tester) async {
        await openSheetFor(
          tester,
          goalKcal: 2480,
          seed: {
            'custom_protein_multiplier': 2.1,
            'custom_fat_multiplier': 0.8,
          },
          locale: locale,
        );
        // 360 logical pixels wide, the text size of the phone.
        tester.view
          ..physicalSize = const Size(900, 4000)
          ..devicePixelRatio = 2.5;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await settle(tester);

        expect(
          tester.takeException(),
          isNull,
          reason: 'no overflow error while the sheet is laid out',
        );
        final cut = <String>[];
        for (final paragraph in tester.renderObjectList<RenderParagraph>(
          find.descendant(
            of: find.byType(SettingsMacroGoalsSheet),
            matching: find.byType(RichText),
          ),
        )) {
          if (paragraph.didExceedMaxLines) {
            cut.add(paragraph.text.toPlainText());
          }
        }
        expect(cut, isEmpty, reason: 'a text that is cut off');
      });
    }
  }
}
