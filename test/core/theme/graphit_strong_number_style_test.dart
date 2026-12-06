import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('graphitStrongNumberStyle is w900 with tabular figures '
        '($name)', (tester) async {
      late TextStyle strong;
      late TextStyle normal;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              strong = context.graphitStrongNumberStyle;
              normal = context.graphitNumberStyle;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(strong.fontWeight, FontWeight.w900);
      expect(strong.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(normal.fontWeight, isNot(FontWeight.w900));
      expect(normal.fontFeatures, contains(const FontFeature.tabularFigures()));
    });
  }
}
