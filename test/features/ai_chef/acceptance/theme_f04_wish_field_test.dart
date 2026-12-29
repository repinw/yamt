// Source: F4 of lib/core/theme/CRITERIA.md: the inline field of a wish in the
// KI-Koch shows its hint whole, at text size 1.0 and 2.0 on 360 × 640.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/ai_chef/presentation/widgets/ai_chef_sheet/ai_chef_pill_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final scale in [1.0, 2.0]) {
    testWidgets('F4: the hint of a wish shows whole at text size $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: AiChefPillRow(
                  keyPrefix: 'wish',
                  label: 'Wünsche',
                  addLabel: 'Wunsch',
                  hint: AppLocalizations.of(context)!.aiChefWishesHint,
                  entries: const [],
                  onAdd: (_) {},
                  onRemove: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(AiChefPillRow.addKey('wish')));
      await tester.pumpAndSettle();

      final hint = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byKey(AiChefPillRow.inputKey('wish')),
          matching: find.text('z. B. Lachs, schnell'),
        ),
      );
      expect(hint.didExceedMaxLines, isFalse);
      if (scale == 1) {
        expect(hint.size.height, lessThan(30), reason: 'one line');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
