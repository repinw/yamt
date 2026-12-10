import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_accent.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_discard_reason_dialog.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_item_remove_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

// K14: on "Aussortieren" ("Anderweitig verbraucht") and "Weggeworfen" ("Zu
// viel gekocht") the title text has a contrast of at least 3:1 against its
// tile, the tile's colour composited on the sheet behind it.

const _openKey = Key('k14_open');
const _minContrast = 3.0;

enum _Sheet { remove, discard }

Future<void> _open(
  WidgetTester tester, {
  required ThemeData theme,
  required _Sheet sheet,
}) async {
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = const Size(411 * 3, 900 * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: _openKey,
              onPressed: () => switch (sheet) {
                _Sheet.remove => showInventoryItemRemoveDialog(
                  context,
                  itemName: 'Skyr',
                  canReduceAmount: true,
                ),
                _Sheet.discard => showInventoryDiscardReasonDialog(
                  context,
                  itemName: 'Skyr',
                ),
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(_openKey));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Colour of the text [title] as painted.
Color _textColor(WidgetTester tester, String title) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
  final color = paragraph.text.style?.color;
  expect(color, isNotNull, reason: 'the title "$title" has a colour');
  return color!;
}

/// The colour of the tile behind [title]: the nearest filled box or ink
/// around it, composited over the surface of the sheet behind the tile.
Color _tileColor(WidgetTester tester, String title, Color sheetSurface) {
  final title0 = find.text(title);
  final tile = find.ancestor(
    of: title0,
    matching: find.byWidgetPredicate((widget) {
      if (widget is Ink) return _fill(widget.decoration) != null;
      if (widget is DecoratedBox) return _fill(widget.decoration) != null;
      return false;
    }, description: 'a filled tile'),
  );
  expect(tile, findsWidgets, reason: 'the title "$title" stands on a tile');
  final widget = tile.evaluate().first.widget;
  final fill = switch (widget) {
    Ink() => _fill(widget.decoration)!,
    DecoratedBox() => _fill(widget.decoration)!,
    _ => throw StateError('no tile'),
  };
  return Color.alphaBlend(fill, sheetSurface);
}

Color? _fill(Decoration? decoration) =>
    decoration is BoxDecoration ? decoration.color : null;

void _expectReadable(
  WidgetTester tester, {
  required String title,
  required ThemeData theme,
  required String label,
}) {
  expect(find.text(title), findsOneWidget, reason: '"$title" shows ($label)');
  final text = _textColor(tester, title);
  final tile = _tileColor(tester, title, theme.colorScheme.surface);
  final ratio = contrastRatio(Color.alphaBlend(text, tile), tile);
  expect(
    ratio,
    greaterThanOrEqualTo(_minContrast),
    reason: '"$title" on its tile has contrast $ratio ($label)',
  );
}

void main() {
  for (final accent in AppAccent.values) {
    for (final dark in [false, true]) {
      final label = '${accent.name}, ${dark ? 'dark' : 'light'}';
      ThemeData theme() =>
          dark ? AppTheme.dark(accent: accent) : AppTheme.light(accent: accent);

      testWidgets(
        'K14: "Anderweitig verbraucht" is readable on Aussortieren ($label)',
        (tester) async {
          await _open(tester, theme: theme(), sheet: _Sheet.remove);
          _expectReadable(
            tester,
            title: 'Anderweitig verbraucht',
            theme: theme(),
            label: label,
          );
        },
      );

      testWidgets(
        'K14: "Zu viel gekocht" is readable on Weggeworfen ($label)',
        (tester) async {
          await _open(tester, theme: theme(), sheet: _Sheet.discard);
          _expectReadable(
            tester,
            title: 'Zu viel gekocht',
            theme: theme(),
            label: label,
          );
        },
      );
    }
  }
}
