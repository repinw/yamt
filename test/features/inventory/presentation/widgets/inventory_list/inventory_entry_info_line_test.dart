import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_info_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/look_text_checks.dart';

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  required double scale,
  required String ofFull,
  String info = 'Milsani',
  String infoEnd = '120 kcal · E 3 · K 12 · F 4',
}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: InventoryEntryInfoLine(
              info: info,
              infoEnd: infoEnd,
              infoStyle: const TextStyle(fontSize: 12),
              ofFull: ofFull,
              ofFullStyle: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  const longStatus =
      'für Hähnchen-Gemüse-Pfanne mit Reis und Erdnusssoße verplant';

  for (final width in [200.0, 300.0, 360.0]) {
    testWidgets('a long status "$longStatus" at text scale 2.0 overflows '
        'nothing and stays right-aligned (width $width)', (tester) async {
      await _pump(tester, width: width, scale: 2, ofFull: longStatus);

      expect(tester.takeException(), isNull);
      final status = paragraphOf(longStatus);
      expect(status, findsOneWidget);
      final box = tester.getRect(status);
      final line = tester.getRect(find.byType(InventoryEntryInfoLine));
      expect(box.right, closeTo(line.right, 0.5));
      expect(box.left, greaterThanOrEqualTo(line.left - 0.5));
      final render = tester.renderObject<RenderParagraph>(status);
      expect(render.didExceedMaxLines, isFalse);
      expectShownInFull(tester, status);
    });
  }

  testWidgets('"von 1000 g" stays on one line, right-aligned, at 2.0', (
    tester,
  ) async {
    await _pump(tester, width: 300, scale: 2, ofFull: 'von 1000 g');

    expect(tester.takeException(), isNull);
    final rect = tester.getRect(paragraphOf('von 1000 g'));
    expect(rect.right, closeTo(300, 0.5));
    expect(rect.height, lessThan(40));
  });

  testWidgets('with a brand, the end of the line is " · 120 kcal", joined by '
      'no-break spaces', (tester) async {
    await _pump(
      tester,
      width: 360,
      scale: 1,
      ofFull: 'von 800 g',
      infoEnd: '120 kcal',
    );

    final texts = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((text) => text.text.toPlainText())
        .toList();
    expect(texts, contains('\u00A0·\u00A0120\u00A0kcal'));
    expect(texts, contains('Milsani'));
  });

  testWidgets('without a brand, only the kcal stand there, with no dot', (
    tester,
  ) async {
    await _pump(
      tester,
      width: 360,
      scale: 1,
      ofFull: 'von 800 g',
      info: '',
      infoEnd: '120 kcal',
    );

    final texts = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((text) => text.text.toPlainText())
        .toList();
    expect(texts, contains('120\u00A0kcal'));
    expect(texts.where((text) => text.contains('·')), isEmpty);
  });
}
