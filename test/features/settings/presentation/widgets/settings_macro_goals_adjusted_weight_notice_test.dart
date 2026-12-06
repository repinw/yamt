import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/settings/presentation/widgets/'
    'settings_macro_goals_sheet/'
    'settings_macro_goals_adjusted_weight_notice.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  Future<void> pumpNotice(WidgetTester tester, {double width = 400}) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SettingsMacroGoalsAdjustedWeightNotice(adjustedWeightKg: 70),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  RenderParagraph note(WidgetTester tester) => tester.renderObject(
    find.textContaining('angepassten Körpergewicht von 70 kg'),
  );

  /// Number of lines the note paints.
  int lines(WidgetTester tester) {
    final paragraph = note(tester);
    final length = paragraph.text.toPlainText().length;
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: length),
    );
    return {for (final box in boxes) box.top.round()}.length;
  }

  testWidgets('the long note shows two lines and "Mehr"', (tester) async {
    await pumpNotice(tester);

    expect(lines(tester), 2);
    expect(note(tester).didExceedMaxLines, isTrue);
    expect(find.text('Mehr'), findsOneWidget);
    expect(find.text('Weniger'), findsNothing);
  });

  testWidgets('"Mehr" shows the whole note and "Weniger" folds it again', (
    tester,
  ) async {
    await pumpNotice(tester);
    final toggle = find.byKey(SettingsMacroGoalsAdjustedWeightNotice.toggleKey);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(lines(tester), greaterThan(2));
    expect(note(tester).didExceedMaxLines, isFalse);
    expect(find.text('Weniger'), findsOneWidget);
    expect(find.text('Mehr'), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(lines(tester), 2);
    expect(find.text('Mehr'), findsOneWidget);
  });

  testWidgets('"Mehr" shows only when the note overflows two lines', (
    tester,
  ) async {
    await pumpNotice(tester, width: 3000);

    expect(note(tester).didExceedMaxLines, isFalse);
    expect(
      find.byKey(SettingsMacroGoalsAdjustedWeightNotice.toggleKey),
      findsNothing,
    );
    expect(find.text('Mehr'), findsNothing);
    expect(find.text('Weniger'), findsNothing);
  });

  testWidgets('"Mehr" and "Weniger" have a tap target of at least 48', (
    tester,
  ) async {
    await pumpNotice(tester);
    final toggle = find.byKey(SettingsMacroGoalsAdjustedWeightNotice.toggleKey);

    expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(toggle).width, greaterThanOrEqualTo(48));

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
  });
}
