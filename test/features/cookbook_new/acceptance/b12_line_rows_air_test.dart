// B12: a typed line of several lines of text keeps clear of the dividing
// lines, a line of one keeps its height, and the number stays level with the
// first line.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_list.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_step_list.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _short = 'Kochen';
const _long =
    'Die Zwiebeln fein würfeln und in etwas Öl bei kleiner Hitze glasig '
    'dünsten, dann die Nudeln zugeben.';

Key _rowKey(int index) => ValueKey<String>('b12-row-$index');

Future<void> _pump(WidgetTester tester, {required double textScale}) async {
  tester.view
    ..physicalSize = const Size(360, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: RecipeLineList(
            numbered: true,
            section: 'step',
            rowKey: _rowKey,
            lines: const [
              RecipeEditorLine(text: _short),
              RecipeEditorLine(text: _long),
            ],
            onChanged: (_, _) {},
            onRemove: (_) {},
          ),
        ),
      ),
    ),
  );
}

Rect _row(WidgetTester tester, int index) =>
    tester.getRect(find.byKey(_rowKey(index)));

Rect _text(WidgetTester tester, int index) => tester.getRect(
  find.descendant(
    of: find.byKey(RecipeLineList.fieldKey('step', index)),
    matching: find.byType(EditableText),
  ),
);

/// How far the baseline of the number of the line [index] lies below the
/// first baseline of its text.
double _numberOffBaseline(WidgetTester tester, int index) {
  double baseline(Finder finder) {
    final box = tester.renderObject<RenderBox>(finder);
    final inBox = box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
    return box.localToGlobal(Offset(0, inBox)).dy;
  }

  final number = find.descendant(
    of: find.descendant(
      of: find.byKey(_rowKey(index)),
      matching: find.byType(RecipeStepNumber),
    ),
    matching: find.byType(RichText),
  );
  final text = find.descendant(
    of: find.byKey(RecipeLineList.fieldKey('step', index)),
    matching: find.byType(TextField),
  );
  return baseline(number) - baseline(text);
}

void main() {
  for (final scale in [1.0, 2.0]) {
    group('B12 at text scale $scale', () {
      testWidgets('a long line has space above and below its text', (
        tester,
      ) async {
        await _pump(tester, textScale: scale);

        final row = _row(tester, 1);
        final text = _text(tester, 1);
        expect(
          text.height,
          greaterThan(_text(tester, 0).height * 1.5),
          reason: 'The long line takes several lines of text.',
        );
        expect(text.top - row.top, greaterThan(0));
        expect(row.bottom - text.bottom, greaterThan(0));
      });

      testWidgets('the number stays level with the first line', (tester) async {
        await _pump(tester, textScale: scale);

        expect(_numberOffBaseline(tester, 0), closeTo(0, 1));
        expect(_numberOffBaseline(tester, 1), closeTo(0, 1));
      });
    });
  }

  testWidgets('B12: a line of one line of text is as high as its button', (
    tester,
  ) async {
    await _pump(tester, textScale: 1);

    expect(
      _row(tester, 0).height,
      tester.getSize(find.byKey(RecipeLineList.removeKey('step', 0))).height,
    );
  });
}
