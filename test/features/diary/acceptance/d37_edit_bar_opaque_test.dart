import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

import '../../home/acceptance/acceptance_harness.dart';
import '../../home/acceptance/bar_geometry.dart';

Finder _fadeIn(Finder of) => find.descendant(
  of: of,
  matching: find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).gradient != null,
  ),
);

void main() {
  for (final inset in [0.0, 24.0]) {
    testWidgets('D37: the tile edit bar is opaque with the page colour beside '
        'and below its card, with $inset px system navigation', (tester) async {
      final shell = await pumpHomeShell(
        tester,
        size: phoneSize,
        calorieEntries: diaryEntries(24),
        bottomInset: inset,
      );
      final homeFade = tester.getRect(_fadeIn(find.byType(HomeBottomNavBar)));
      shell.container
          .read(diaryDashboardEditControllerProvider.notifier)
          .start();
      await settle(tester);
      await scrollBy(tester, 120);

      final box = tester.getRect(find.byKey(DiaryDashboardKeys.editBar));
      final card = tester.getRect(find.byKey(DiaryTileEditKeys.editBar));
      final paper = FoodLabelColors.of(
        tester.element(find.byKey(DiaryTileEditKeys.editBar)),
      ).paper;
      final pixels = await screenPixels(tester);
      final width = tester.view.physicalSize.width.toInt();
      final height = tester.view.physicalSize.height.toInt();
      final wrong = <Offset>[];
      for (var y = box.top.ceil(); y < height; y += 1) {
        for (var x = 0; x < width; x += 1) {
          if (card.inflate(2).contains(Offset(x + .5, y + .5))) {
            continue;
          }
          if (!_isPaper(pixels, (y * width + x) * 4, paper)) {
            wrong.add(Offset(x.toDouble(), y.toDouble()));
          }
        }
      }
      expect(
        wrong,
        isEmpty,
        reason:
            '${wrong.length} pixels in the bar box $box are not the paper '
            'colour, first ${wrong.isEmpty ? null : wrong.first}',
      );

      // Above the bar the page fades over the height it fades above the home
      // bar.
      final fades = _fadeIn(find.byKey(DiaryDashboardKeys.editBar));
      expect(fades, findsOneWidget, reason: 'the edit bar has a fade strip');
      final fade = tester.getRect(fades);
      expect(fade.height, homeFade.height);
      expect(fade.bottom, box.top);
    });
  }
}

bool _isPaper(ByteData data, int i, Color paper) {
  final expected = [
    (paper.r * 255).round(),
    (paper.g * 255).round(),
    (paper.b * 255).round(),
  ];
  for (var c = 0; c < 3; c += 1) {
    if ((data.getUint8(i + c) - expected[c]).abs() > 2) {
      return false;
    }
  }
  return true;
}
