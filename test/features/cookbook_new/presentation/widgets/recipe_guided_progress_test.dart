import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_guided_progress.dart';

Future<void> _pump(WidgetTester tester, int filled) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: RecipeGuidedProgress(filled: filled)),
  ),
);

void main() {
  for (var filled = 0; filled <= 3; filled++) {
    testWidgets('filled $filled lights the first $filled segments', (
      tester,
    ) async {
      await _pump(tester, filled);

      expect(find.byKey(RecipeGuidedProgress.barKey), findsOneWidget);
      for (var n = 1; n <= RecipeGuidedProgress.segmentCount; n++) {
        expect(
          find.byKey(ValueKey<String>('recipe-guided-progress-$n')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey<String>('recipe-guided-progress-$n-filled')),
          n <= filled ? findsOneWidget : findsNothing,
        );
      }
    });
  }

  testWidgets('the bar has no semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, 2);

    expect(
      find.descendant(
        of: find.byKey(RecipeGuidedProgress.barKey),
        matching: find.byType(Semantics),
      ),
      findsNothing,
    );
    expect(
      tester.getSemantics(find.byKey(RecipeGuidedProgress.barKey)).label,
      isEmpty,
    );
    handle.dispose();
  });
}
