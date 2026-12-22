import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_item_icon_server.dart';

// Source: B5 in lib/core/theme/CRITERIA.md, as changed 2026-12-22 (#967): the
// placeholder with the initial is the last step; an item without a picture
// shows its drawn icon on the same surface when it has one.
//
// "Apfel" with no picture and no icon shows "A"; with a drawn icon it shows
// the drawing on the same surface, radius 12 and hairline, and no letter.

const _key = ValueKey<String>('picture');

Future<void> _pump(WidgetTester tester, {String? icon}) {
  final server = FakeItemIconServer();
  return tester.pumpWidget(
    ProviderScope(
      overrides: [itemIconHttpClientProvider.overrideWithValue(server.client)],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 80,
              height: 80,
              child: AppItemPicture(key: _key, name: 'Apfel', icon: icon),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('B5: "Apfel" with no picture and no icon shows the muted "A"', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      find.descendant(
        of: find.descendant(
          of: find.byKey(_key),
          matching: find.byType(AppImagePlaceholder),
        ),
        matching: find.text('A'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(AppItemPicture.iconKey('apfel')), findsNothing);
  });

  testWidgets('B5: with a drawn icon the drawing stands on the same surface '
      'and the muted initial does not show', (tester) async {
    await _pump(tester, icon: 'apfel');
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.descendant(
        of: find.byKey(_key),
        matching: find.byKey(AppItemPicture.iconKey('apfel')),
      ),
      findsOneWidget,
    );
    expect(find.text('A'), findsNothing);
    final expected = AppTheme.light().colorScheme.surfaceContainerHighest;
    var surface = false;
    var radius = false;
    var hairline = false;
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byKey(_key),
        matching: find.byType(DecoratedBox),
      ),
    )) {
      final decoration = box.decoration;
      if (decoration is! BoxDecoration) continue;
      if (decoration.color == expected) surface = true;
      final r = decoration.borderRadius;
      if (r is BorderRadius && r.topLeft.x == 12) radius = true;
      final b = decoration.border;
      if (b is Border && b.top.width > 0 && b.top.width <= 1) hairline = true;
      expect(decoration.gradient, isNull, reason: 'no lime gradient');
    }
    expect(surface, isTrue, reason: 'surface-variant colour');
    expect(radius, isTrue, reason: 'radius 12');
    expect(hairline, isTrue, reason: 'hairline');
  });
}
