import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_steps_card/diary_steps_card.dart';

import '../../../acceptance/tile_edit_harness.dart';

void main() {
  for (final width in <double>[288, 328]) {
    testWidgets('the steps tile at grid width $width, 4x1, shows its content '
        'inside its card without overflow', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.steps, size: DiaryTileSize.s4x1)],
        hidden: [
          for (final spec in diaryDashboardTileSpecs)
            if (spec.id != DiaryTileIds.steps) spec.id,
        ],
      );
      await harness.pumpDiary(tester);
      await setGridWidth(tester, width);

      final card = slotRect(tester, DiaryTileIds.steps);
      final content = tester.getRect(find.byType(DiaryStepsCard));
      expect(card.width, closeTo(width, 0.5));
      expect(content.top, greaterThanOrEqualTo(card.top - 0.5));
      expect(content.bottom, lessThanOrEqualTo(card.bottom + 0.5));
      expect(content.left, greaterThanOrEqualTo(card.left - 0.5));
      expect(content.right, lessThanOrEqualTo(card.right + 0.5));
      expect(tester.takeException(), isNull);
    });
  }
}
