import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _line = AppMacroLine(kcal: 1234, protein: 45.5, carbs: 120, fat: 33);

Future<void> _pump(WidgetTester tester, Widget child, double scale) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: Scaffold(
        body: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  );
}

RenderBox _box(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byType(AppMacroLine));

RenderParagraph _paragraph(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byType(AppMacroLine),
        matching: find.byType(RichText),
      ),
    );

void main() {
  for (final scale in [1.0, 2.0]) {
    for (final width in [120.0, 200.0, 400.0]) {
      testWidgets('under IntrinsicHeight at scale $scale and width $width: '
          'no exception, height is the height of the text, dry layout equals '
          'real layout', (tester) async {
        await _pump(
          tester,
          SizedBox(
            width: width,
            child: const IntrinsicHeight(child: _line),
          ),
          scale,
        );

        expect(tester.takeException(), isNull);
        final box = _box(tester);
        final textHeight = _paragraph(tester).size.height;
        expect(box.size.height, textHeight);
        expect(box.getMinIntrinsicHeight(width), textHeight);
        expect(box.getMaxIntrinsicHeight(width), textHeight);
        expect(box.getDryLayout(box.constraints), box.size);
      });
    }

    testWidgets('under IntrinsicWidth at scale $scale: no exception, the '
        'width is the one-line width, dry layout equals real layout', (
      tester,
    ) async {
      await _pump(tester, const IntrinsicWidth(child: _line), scale);

      expect(tester.takeException(), isNull);
      final box = _box(tester);
      // The one-line width, or the width of the screen where that is wider.
      final screen =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(
        box.size.width,
        math.min(box.getMaxIntrinsicWidth(double.infinity), screen),
      );
      expect(
        box.getMinIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(box.size.width),
      );
      expect(box.getDryLayout(box.constraints), box.size);
      expect(box.size.height, _paragraph(tester).size.height);
    });

    testWidgets('at scale $scale the narrowest width holds the widest group '
        'and every group fits on a line of its own', (tester) async {
      await _pump(tester, const IntrinsicWidth(child: _line), scale);

      final box = _box(tester);
      final narrow = box.getMinIntrinsicWidth(double.infinity);
      // A line as wide as the narrowest width stacks the groups: the height
      // grows over the one-line height and every group is still whole.
      final oneLine = box.getMinIntrinsicHeight(
        box.getMaxIntrinsicWidth(double.infinity),
      );
      expect(box.getMinIntrinsicHeight(narrow), greaterThan(oneLine));
    });
  }
}
