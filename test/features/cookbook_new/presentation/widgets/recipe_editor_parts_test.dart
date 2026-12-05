import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_editor_draft.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_actions.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_add_field.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_list.dart';
import 'package:yamt/l10n/app_localizations.dart';

Widget _host(Widget child, {Widget? bottom}) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child, bottomNavigationBar: bottom),
);

RecipeEditorActions _actions(RecipeEditorDraft draft) => RecipeEditorActions(
  draft: draft,
  isSaving: false,
  onScan: () {},
  onPaste: () {},
  onSave: () {},
);

const _flour = RecipeEditorLine(text: '200 g Flour');

String? _missing(WidgetTester tester) => tester
    .widgetList<Text>(find.byKey(RecipeEditorActions.missingKey))
    .singleOrNull
    ?.data;

void main() {
  group('RecipeEditorActions', () {
    testWidgets('names a missing name and ingredient', (tester) async {
      await tester.pumpWidget(_host(_actions(const RecipeEditorDraft())));

      expect(_missing(tester), 'Still needed: a name and an ingredient');
    });

    testWidgets('names a missing name', (tester) async {
      await tester.pumpWidget(
        _host(_actions(const RecipeEditorDraft(ingredients: [_flour]))),
      );

      expect(_missing(tester), 'Still needed: a name');
    });

    testWidgets('names a missing ingredient', (tester) async {
      await tester.pumpWidget(
        _host(_actions(const RecipeEditorDraft(name: 'Bread'))),
      );

      expect(_missing(tester), 'Still needed: an ingredient');
    });

    testWidgets('a blank name counts as missing', (tester) async {
      await tester.pumpWidget(
        _host(
          _actions(const RecipeEditorDraft(name: '  ', ingredients: [_flour])),
        ),
      );

      expect(_missing(tester), 'Still needed: a name');
    });

    testWidgets('is gone once name and ingredient are there', (tester) async {
      await tester.pumpWidget(
        _host(
          _actions(
            const RecipeEditorDraft(name: 'Bread', ingredients: [_flour]),
          ),
        ),
      );

      expect(find.byKey(RecipeEditorActions.missingKey), findsNothing);
      expect(find.byKey(RecipeEditorActions.saveKey), findsOneWidget);
    });
  });

  group('RecipeLineList and RecipeLineAddField', () {
    const addKey = ValueKey<String>('add');

    /// A list of [initial] lines with an add field under it; `texts` holds
    /// what the page knows.
    Future<List<String>> pump(
      WidgetTester tester,
      List<String> initial, {
      Size size = const Size(400, 500),
      double barHeight = 0,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final texts = [...initial];
      final adds = TextEditingController();
      addTearDown(adds.dispose);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: Column(
                children: [
                  RecipeLineList(
                    lines: [for (final t in texts) RecipeEditorLine(text: t)],
                    onChanged: (index, text) => setState(() {
                      if (text.isEmpty) {
                        texts.removeAt(index);
                      } else {
                        texts[index] = text;
                      }
                    }),
                    onRemove: (index) => setState(() => texts.removeAt(index)),
                  ),
                  RecipeLineAddField(
                    fieldKey: addKey,
                    controller: adds,
                    hint: 'hint',
                    addTooltip: 'Add',
                    onAdd: (text) => setState(() => texts.add(text)),
                  ),
                ],
              ),
            ),
          ),
          bottom: SizedBox(height: barHeight),
        ),
      );
      return texts;
    }

    testWidgets('typing in a line and pressing done changes that line', (
      tester,
    ) async {
      final texts = await pump(tester, ['200 g Flour', '1 Onion']);

      await tester.enterText(find.text('1 Onion'), '2 Onions');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(texts, ['200 g Flour', '2 Onions']);
    });

    testWidgets('a tap on a button outside the field commits the edit that '
        'was not sent with done and keeps no focus', (tester) async {
      final texts = ['200 g Flour', '1 Onion'];
      List<String>? atSave;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                RecipeLineList(
                  lines: [for (final t in texts) RecipeEditorLine(text: t)],
                  onChanged: (index, text) => setState(() {
                    texts[index] = text;
                  }),
                  onRemove: (index) => setState(() => texts.removeAt(index)),
                ),
                TextButton(
                  key: const ValueKey<String>('save'),
                  onPressed: () => atSave = [...texts],
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      );

      // The keyboard is closed by hand: the field keeps its focus and never
      // gets "done".
      await tester.enterText(find.text('1 Onion'), '2 Onions');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save')));
      await tester.pumpAndSettle();

      expect(atSave, ['200 g Flour', '2 Onions']);
    });

    testWidgets('the remove button removes its line', (tester) async {
      final texts = await pump(tester, ['200 g Flour', '1 Onion', 'Salt']);

      await tester.tap(find.byTooltip('Remove').at(1));
      await tester.pumpAndSettle();

      expect(texts, ['200 g Flour', 'Salt']);
      expect(find.text('1 Onion'), findsNothing);
    });

    testWidgets('an emptied line, removed with its own x, takes no other '
        'line with it', (tester) async {
      final texts = await pump(tester, ['A', 'B', 'C']);

      await tester.enterText(find.text('A'), '');
      await tester.pump();
      await tester.tap(find.byTooltip('Remove').at(0));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(texts, ['B', 'C']);
    });

    testWidgets('an emptied last line, removed with its own x, throws '
        'nothing', (tester) async {
      final texts = await pump(tester, ['A', 'B', 'C']);

      await tester.enterText(find.text('C'), '');
      await tester.pump();
      await tester.tap(find.byTooltip('Remove').at(2));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(texts, ['A', 'B']);
    });

    testWidgets('an emptied line and the x of another line: only the '
        'tapped line goes by the tap', (tester) async {
      final texts = await pump(tester, ['A', 'B', 'C']);

      await tester.enterText(find.text('A'), '');
      await tester.pump();
      await tester.tap(find.byTooltip('Remove').at(1));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // B is gone by the tap; A may go as it lost the focus while empty.
      expect(texts, isNot(contains('B')));
      expect(texts, contains('C'));
    });

    testWidgets('a scroll outside an edited field keeps its focus', (
      tester,
    ) async {
      await pump(tester, [
        'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', //
      ], size: const Size(400, 300));

      await tester.enterText(find.text('a'), 'a2');
      await tester.pump();
      await tester.drag(find.text('l'), const Offset(0, -150));
      await tester.pumpAndSettle();

      final field = tester.widget<EditableText>(
        find.byType(EditableText).first,
      );
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('an emptied line goes away', (tester) async {
      final texts = await pump(tester, ['Knead', 'Bake']);

      await tester.enterText(find.text('Knead'), '  ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(texts, ['Bake']);
    });

    testWidgets('the add field stays in view above the bottom bar after '
        'each added line', (tester) async {
      const barHeight = 120.0;
      final texts = await pump(tester, [
        'a',
        'b',
        'c',
        'd',
        'e',
      ], barHeight: barHeight);
      final field = find.byKey(addKey);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();

      for (final text in ['f', 'g', 'h']) {
        await tester.enterText(field, text);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        final rect = tester.getRect(field);
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.bottom, lessThanOrEqualTo(500 - barHeight));
      }
      expect(texts, ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']);
    });

    testWidgets('an empty add field adds nothing', (tester) async {
      final texts = await pump(tester, ['a']);

      await tester.enterText(find.byKey(addKey), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(texts, ['a']);
    });
  });
}
