import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';

const _title =
    'Ein sehr langer Titel einer Einstellung der mehrere Zeilen braucht';
const _subtitle =
    'Eine ebenso lange Beschreibung dieser Einstellung, die bei großer '
    'Schrift ebenfalls umbrechen muss und nicht abgeschnitten werden darf';

Future<void> _pump(WidgetTester tester, Widget tile, {double scale = 2}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: tile)),
    ),
  );
}

void main() {
  testWidgets('a long title and subtitle show in full at text size 2.0', (
    tester,
  ) async {
    await _pump(
      tester,
      SettingsTile(
        icon: Icons.info_outline_rounded,
        title: _title,
        subtitle: _subtitle,
        onTap: () {},
      ),
    );
    for (final t in [_title, _subtitle]) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(t));
      expect(paragraph.didExceedMaxLines, isFalse, reason: t);
      expect(paragraph.text.toPlainText(), t);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a row without a subtitle is at least 48 high', (tester) async {
    await _pump(
      tester,
      SettingsTile(
        icon: Icons.info_outline_rounded,
        title: 'Kurz',
        onTap: () {},
      ),
    );
    expect(
      tester.getSize(find.byType(SettingsTile)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('a row without onTap is not stretched to 48', (tester) async {
    await _pump(
      tester,
      const SettingsTile(icon: Icons.info_outline_rounded, title: 'Kurz'),
      scale: 1,
    );
    expect(tester.getSize(find.byType(SettingsTile)).height, lessThan(48));
  });
}
