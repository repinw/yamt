import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/diary_quick_eat_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_meals_section_keys.dart';

import '../../home/acceptance/action_panel_harness.dart';
import '../../product_search_hub/acceptance/search_hub_harness.dart';

void main() {
  testWidgets(
    'L1: the quick action "Mit KI schätzen" under Essen shows the KI icon',
    (tester) async {
      await openActionPanel(tester, HomeTabPanel.tagebuch);
      expect(find.text('Mit KI schätzen'), findsOneWidget);
      expectKiIcon(
        find.byKey(
          DiaryMealsSectionKeys.quickEatSource(DiaryQuickEatSource.ai),
        ),
        mustNot: [Icons.edit_note_rounded],
      );
    },
  );
}
