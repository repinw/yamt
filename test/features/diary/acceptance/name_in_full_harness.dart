// Shared setup of the look tests "long names show in full" (K59 to K61): a
// phone 360 wide, a chosen text size, and the check that a text shows whole.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The text sizes the criteria name.
const nameInFullScales = [1.0, 1.3, 2.0];

/// Pumps [child] on a phone 360 wide in German at [scale].
Future<void> pumpPhone(
  WidgetTester tester,
  Widget child, {
  required double scale,
}) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pump();
}

RenderParagraph _paragraph(WidgetTester tester, Finder text) {
  expect(text, findsOneWidget, reason: 'the full text is in the tree');
  return tester.renderObject<RenderParagraph>(
    find.descendant(of: text, matching: find.byType(RichText)).first,
  );
}

/// Expects the text found by [text] to show whole: no "…" and no lines lost.
void expectShownInFull(WidgetTester tester, Finder text, String why) {
  final paragraph = _paragraph(tester, text);
  expect(paragraph.didExceedMaxLines, isFalse, reason: '$why is cut');
  expect(
    paragraph.text.toPlainText().contains('…'),
    isFalse,
    reason: '$why has an ellipsis',
  );
}

/// Expects the text found by [text] to stand on one line (never split).
void expectOneLine(WidgetTester tester, Finder text, String why) {
  final paragraph = _paragraph(tester, text);
  final plain = paragraph.text.toPlainText();
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: plain.length),
  );
  expect(
    boxes.map((b) => b.top.round()).toSet().length,
    1,
    reason: '$why is split over lines',
  );
  expect(paragraph.didExceedMaxLines, isFalse, reason: '$why is cut');
}
