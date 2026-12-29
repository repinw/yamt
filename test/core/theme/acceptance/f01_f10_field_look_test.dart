// Source: F1, F2, F6 and F10 of lib/core/theme/CRITERIA.md (issue #1021):
// every input field has one look, and it comes from the app theme. The
// colours and limits are the ones the criteria name. Not tested here (phone
// only): how the fields look beside other controls.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_input_theme.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_dropdown_button.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_voice_button.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_list.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/kitchen_utensil_fields.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_note_field.dart';

import 'acceptance_harness.dart';

/// What the criteria say about one design.
typedef _Design = ({
  String name,
  ThemeData theme,
  Color fill,
  Color rest,
  Color focus,
  Color error,
  Color missing,
  List<(String, Color, double)> grounds,
});

final List<_Design> _designs = [
  (
    name: 'light',
    theme: AppTheme.light(),
    fill: const Color(0xFFD6D6D1),
    rest: const Color(0xFFC4C4BF),
    focus: const Color(0xFF4F6A00),
    error: const Color(0xFFBA1A1A),
    missing: const Color(0xFFB6E21F),
    grounds: [
      ('sheet', const Color(0xFFFAFAF8), 1.3),
      ('page', const Color(0xFFEBEBE8), 1.2),
    ],
  ),
  (
    name: 'dark',
    theme: AppTheme.dark(),
    fill: const Color(0xFF2A2B2B),
    rest: const Color(0xFF393A3A),
    focus: const Color(0xFFC7F23A),
    error: const Color(0xFFFFB4AB),
    missing: const Color(0xFFC7F23A),
    grounds: [
      ('sheet', const Color(0xFF1B1C1C), 1.15),
      ('page', const Color(0xFF121313), 1.15),
    ],
  ),
];

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// The decorations the fields inside [of] are really drawn with.
List<InputDecoration> _drawn(WidgetTester tester, Finder of) => tester
    .widgetList<InputDecorator>(
      find.descendant(
        of: of,
        matching: find.byType(InputDecorator),
        matchRoot: true,
      ),
    )
    .map((decorator) => decorator.decoration)
    .toList();

void _expectLine(InputBorder? border, Color color, double width, String when) {
  expect(border, isA<OutlineInputBorder>(), reason: '$when: a line all round');
  final line = border! as OutlineInputBorder;
  expect(line.borderSide.color, color, reason: '$when: colour');
  expect(line.borderSide.width, width, reason: '$when: width');
  expect(line.borderRadius, BorderRadius.circular(12), reason: '$when: 12');
}

void _expectShape(InputDecoration drawn, _Design design, String field) {
  expect(drawn.filled, isTrue, reason: '$field is filled');
  expect(drawn.fillColor, design.fill, reason: '$field: fill');
  _expectLine(drawn.enabledBorder, design.rest, 1, '$field, no focus');
  _expectLine(drawn.focusedBorder, design.focus, 2, '$field, focus');
  _expectLine(drawn.errorBorder, design.error, 1, '$field, error');
  _expectLine(
    drawn.focusedErrorBorder,
    design.error,
    2,
    '$field, error and focus',
  );
}

void main() {
  for (final design in _designs) {
    group(design.name, () {
      testWidgets('F1: a field that sets no look of its own is filled, with '
          'corners 12 and the line of each state', (tester) async {
        await pumpGerman(tester, const TextField(), theme: design.theme);

        _expectShape(
          _drawn(tester, find.byType(TextField)).single,
          design,
          'text field',
        );
      });

      testWidgets('F1: a drop-down field has the same shape', (tester) async {
        await pumpGerman(
          tester,
          AppDropdownButtonFormField<int>(
            initialValue: 1,
            items: const [DropdownMenuItem(value: 1, child: Text('Eins'))],
            onChanged: (_) {},
          ),
          theme: design.theme,
        );

        _expectShape(
          _drawn(tester, find.byType(AppDropdownButtonFormField<int>)).single,
          design,
          'drop-down',
        );
      });

      testWidgets('F1: a drop-down keeps the green line after a pick, until '
          'another field gets the focus', (tester) async {
        await pumpGerman(
          tester,
          Column(
            children: [
              AppDropdownButtonFormField<int>(
                initialValue: 1,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Eins')),
                  DropdownMenuItem(value: 2, child: Text('Zwei')),
                ],
                onChanged: (_) {},
              ),
              const TextField(key: ValueKey('other')),
            ],
          ),
          theme: design.theme,
        );
        bool focused() => tester
            .widget<InputDecorator>(
              find.descendant(
                of: find.byType(AppDropdownButtonFormField<int>),
                matching: find.byType(InputDecorator),
              ),
            )
            .isFocused;
        expect(focused(), isFalse);

        await tester.tap(find.text('Eins'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Zwei').last);
        await tester.pumpAndSettle();
        expect(focused(), isTrue, reason: 'after the pick');

        await tester.tap(find.byKey(const ValueKey('other')));
        await tester.pumpAndSettle();
        expect(focused(), isFalse, reason: 'another field has the focus');
      });

      testWidgets('F3: the microphone is green while it listens, else muted', (
        tester,
      ) async {
        for (final (listening, color) in [
          (true, design.focus),
          (false, design.theme.extension<FoodLabelColors>()!.muted),
        ]) {
          await pumpGerman(
            tester,
            TextVoiceSearchVoiceButton(
              enabled: true,
              isListening: listening,
              onPressed: () {},
              tooltip: 'Sprechen',
            ),
            theme: design.theme,
          );
          await tester.pumpAndSettle();
          expect(
            tester.widget<Icon>(find.byType(Icon)).color,
            color,
            reason: 'listening: $listening',
          );
        }
      });

      test(
        'F1: a required field that is still empty has a line of its own',
        () {
          _expectLine(
            appMissingFieldBorder(design.theme.extension<FoodLabelColors>()!),
            design.missing,
            2,
            'required, still empty',
          );
        },
      );

      for (final (name, ground, limit) in design.grounds) {
        test('F2: the fill stands out from the $name by $limit : 1', () {
          final fill = design.theme.inputDecorationTheme.fillColor!;

          expect(_contrast(fill, ground), greaterThanOrEqualTo(limit));
        });
      }

      test('F2: page and sheet have the colours the limits are taken from', () {
        final colors = design.theme.extension<FoodLabelColors>()!;

        expect([
          colors.card,
          colors.paper,
        ], design.grounds.map((ground) => ground.$2));
      });

      testWidgets('F6: the note of the shopping list, the utensil fields and '
          'the search field have the shape of the theme', (tester) async {
        final controllers = List.generate(3, (_) => TextEditingController());
        for (final controller in controllers) {
          addTearDown(controller.dispose);
        }
        await pumpGerman(
          tester,
          Column(
            children: [
              ShoppingNoteField(note: '', onSave: (_) async => true),
              KitchenUtensilFields(
                nameController: controllers[0],
                weightController: controllers[1],
                onNameChanged: () {},
              ),
              TextVoiceSearchBar(
                controller: controllers[2],
                fieldKey: const ValueKey('search'),
                hintText: 'Suchen',
              ),
            ],
          ),
          theme: design.theme,
        );

        for (final (type, count) in [
          (ShoppingNoteField, 1),
          (KitchenUtensilFields, 2),
          (TextVoiceSearchBar, 1),
        ]) {
          final drawn = _drawn(tester, find.byType(type));
          expect(drawn, hasLength(count), reason: '$type');
          for (final decoration in drawn) {
            _expectShape(decoration, design, '$type');
          }
        }
      });

      testWidgets('F10: the text of a recipe line has no fill and no line, '
          'also while I type', (tester) async {
        await pumpGerman(
          tester,
          RecipeLineList(
            lines: const [RecipeEditorLine(text: '1 Zwiebel')],
            onChanged: (_, _) {},
            onRemove: (_) {},
          ),
          theme: design.theme,
        );
        await tester.tap(find.byKey(RecipeLineList.fieldKey('ingredient', 0)));
        await tester.pump();

        final drawn = _drawn(tester, find.byType(RecipeLineList)).single;
        expect(drawn.filled, isFalse);
        for (final border in [
          drawn.border,
          drawn.enabledBorder,
          drawn.focusedBorder,
          drawn.errorBorder,
          drawn.focusedErrorBorder,
        ]) {
          expect(border, InputBorder.none);
        }
      });
    });
  }
}
