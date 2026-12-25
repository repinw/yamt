// B21: the "+" of an add field looks active with text and inactive without,
// and a tap on it does what it did before.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_add_field.dart';

void main() {
  final plus = find.byIcon(Icons.add_rounded);

  Color iconColor(WidgetTester tester) =>
      IconTheme.of(tester.element(plus)).color!;

  Color? fill(WidgetTester tester) => tester
      .widget<Material>(
        find
            .descendant(
              of: find.byType(IconButton),
              matching: find.byType(Material),
            )
            .first,
      )
      .color;

  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    testWidgets('B21: ${theme.brightness.name}: accent with a dark plus with '
        'text, grey without', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final added = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: RecipeLineAddField(
              controller: controller,
              hint: 'hint',
              addTooltip: 'add',
              onAdd: added.add,
              fieldKey: const ValueKey('field'),
              autofocus: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final scheme = theme.colorScheme;

      expect(fill(tester), isNot(scheme.primary), reason: 'empty field');
      expect(iconColor(tester), isNot(scheme.onPrimary), reason: 'empty field');

      await tester.enterText(find.byType(TextField), 'Salz');
      await tester.pumpAndSettle();
      expect(fill(tester), scheme.primary);
      expect(iconColor(tester), scheme.onPrimary);

      await tester.tap(plus);
      await tester.pumpAndSettle();
      expect(added, ['Salz']);
      expect(fill(tester), isNot(scheme.primary), reason: 'emptied again');

      // As before: a tap on the empty field's plus closes the keyboard.
      await tester.tap(plus);
      await tester.pumpAndSettle();
      expect(added, ['Salz']);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  }
}
