import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _line = AppMacroLine(kcal: 1234, protein: 45.5, carbs: 120, fat: 33);

Future<void> _pump(WidgetTester tester, double width, double scale) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
        ),
        child: app!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(child: _line),
                Flexible(child: Text('rechts')),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  for (final scale in [1.0, 2.0]) {
    for (final width in [120.0, 260.0, 420.0]) {
      testWidgets('a baseline-aligned Row answers a dry layout with the '
          'macro line in it (width $width, scale $scale)', (tester) async {
        await _pump(tester, width, scale);
        final row = tester.renderObject<RenderFlex>(find.byType(Row).first);
        final constraints = BoxConstraints.loose(Size(width, 800));

        final dry = row.getDryLayout(constraints);

        expect(dry.width, lessThanOrEqualTo(width));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
