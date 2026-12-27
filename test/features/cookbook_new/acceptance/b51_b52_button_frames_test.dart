// B51, B52 (look findings of the phone test 2026-12-27): "⋯" on the recipe
// photo has the shape and size of the heart; "Frei kochen", the switch buttons
// that are not chosen, and the portions stepper have a frame. The pages run
// with the app's own themes, because the shapes come from them.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

const _favorite = ValueKey<String>('recipe-favorite');
const _portions = ValueKey<String>('recipe-portions');

Future<CookbookAcceptance> _app(WidgetTester tester, ThemeData theme) async {
  final app = await CookbookAcceptance.open(
    recipes: [listRecipe('oat', 'Overnight Oats', kcal: 403)],
  );
  app
    ..listOptions()
    ..appBuilder = (context, child) => Theme(data: theme, child: child!);
  await app.start(tester);
  return app;
}

/// The surfaces that are painted under the middle of [finder], no larger than
/// [maxHeight]: the button or field itself.
List<Material> _surfaces(
  WidgetTester tester,
  Finder finder, {
  double maxHeight = 64,
}) {
  final center = tester.getCenter(finder);
  return [
    for (final element in find.byType(Material).evaluate())
      if (element.renderObject case final RenderBox box
          when box.size.height <= maxHeight &&
              (box.localToGlobal(Offset.zero) & box.size).contains(center) &&
              (element.widget as Material).color != Colors.transparent &&
              (element.widget as Material).type != MaterialType.transparency)
        element.widget as Material,
  ];
}

/// The frame of the surface of [finder].
BorderSide _frame(WidgetTester tester, Finder finder) {
  final surfaces = _surfaces(tester, finder);
  expect(surfaces, hasLength(1), reason: 'one surface under $finder');
  final shape = surfaces.single.shape;
  return shape is OutlinedBorder ? shape.side : BorderSide.none;
}

Matcher get _framed => isA<BorderSide>()
    .having((side) => side.style, 'style', BorderStyle.solid)
    .having((side) => side.width, 'width', greaterThan(0))
    .having((side) => side.color.a, 'opacity', greaterThan(0));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('B51: "⋯" has the shape and the size of the heart', (
    tester,
  ) async {
    final app = await _app(tester, AppTheme.light());
    await app.openRecipe(tester, 'oat');

    ({ShapeBorder? shape, Size size}) surfaceOf(Finder finder) {
      final surface = _surfaces(tester, finder).single;
      return (
        shape: surface.shape,
        size: tester.getSize(find.byWidget(surface)),
      );
    }

    final heart = surfaceOf(find.byKey(_favorite));
    final menu = surfaceOf(find.byKey(recipeMenuKey));

    expect(menu.size, heart.size);
    expect(heart.shape, isA<RoundedRectangleBorder>());
    expect(menu.shape, isA<RoundedRectangleBorder>());
    expect(
      (menu.shape! as RoundedRectangleBorder).borderRadius,
      (heart.shape! as RoundedRectangleBorder).borderRadius,
    );
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('B52: in the $name design "Frei kochen" and the switch '
        'buttons that are not chosen have a frame, the chosen one none', (
      tester,
    ) async {
      final app = await _app(tester, theme);

      expect(_frame(tester, find.byKey(ListKeys.freeCooking)), _framed);
      for (final chosen in CardRow.values) {
        await app.chooseRow(tester, chosen);
        for (final row in CardRow.values) {
          final frame = _frame(tester, find.byKey(ListKeys.switchButton(row)));
          if (row == chosen) {
            expect(frame.style, BorderStyle.none, reason: row.label);
          } else {
            expect(frame, _framed, reason: row.label);
          }
        }
      }
    });

    testWidgets('B52: in the $name design the portions stepper of the recipe '
        'page has a frame', (tester) async {
      final app = await _app(tester, theme);
      await app.openRecipe(tester, 'oat');

      expect(_frame(tester, find.byKey(_portions)), _framed);
    });
  }
}
