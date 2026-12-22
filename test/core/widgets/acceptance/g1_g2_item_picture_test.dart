import 'dart:convert';
import 'dart:typed_data';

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

// Source: G1, G2 and G4 in lib/core/widgets/CRITERIA.md (#967), at the
// widget `AppItemPicture({required name, icon, imageUrl, imageBytes})`:
// a picture first, then the icon it is given, else the letter; it draws and
// never asks the server by itself.
//
// A product picture that "loads" is a small PNG in `imageBytes`; one that
// "fails to load" is bytes that are no image. A failing address cannot be
// told from a slow one in a widget test (as in K89), so that stays with the
// bytes.

const _pictureKey = ValueKey<String>('picture-under-test');

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA6'
  '0e6kgAAAABJRU5ErkJggg==',
);

final Uint8List _notAnImage = Uint8List.fromList([1, 2, 3, 4, 5]);

Future<FakeItemIconServer> _pump(
  WidgetTester tester, {
  String name = 'Milch',
  String? icon,
  Uint8List? imageBytes,
  ThemeData? theme,
  double size = 80,
  double? height,
}) async {
  final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [itemIconHttpClientProvider.overrideWithValue(server.client)],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: size,
              height: height ?? size,
              child: AppItemPicture(
                key: _pictureKey,
                name: name,
                icon: icon,
                imageBytes: imageBytes,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  // The bytes of a picture are decoded outside of fake time.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  return server;
}

Finder get _picture => find.byKey(_pictureKey);

Finder _icon(String name) => find.descendant(
  of: _picture,
  matching: find.byKey(AppItemPicture.iconKey(name)),
);

Finder get _letterSurface =>
    find.descendant(of: _picture, matching: find.byType(AppImagePlaceholder));

void main() {
  group('G1: a picture, then the icon, then the letter', () {
    testWidgets('G1: a product picture that loads stays; no icon in its '
        'place', (tester) async {
      await _pump(tester, icon: 'milch', imageBytes: _png);

      expect(
        find.descendant(of: _picture, matching: find.byType(Image)),
        findsOneWidget,
      );
      expect(_icon('milch'), findsNothing);
      expect(_letterSurface, findsNothing);
    });

    testWidgets('G1: a product picture that fails to load, the stored icon '
        '`milch`: `milch`', (tester) async {
      await _pump(tester, icon: 'milch', imageBytes: _notAnImage);

      expect(_icon('milch'), findsOneWidget);
      expect(_letterSurface, findsNothing);
    });

    testWidgets('G1: a product picture that fails to load, nothing stored: '
        'the letter "M"; the server is not asked', (tester) async {
      final server = await _pump(tester, imageBytes: _notAnImage);
      await pumpForAsking(tester);

      expect(
        find.descendant(of: _letterSurface, matching: find.text('M')),
        findsOneWidget,
      );
      expect(find.byKey(AppItemPicture.iconKey('joghurt')), findsNothing);
      expect(server.askedNames, isEmpty);
    });

    testWidgets('G1: the stored icon `milch` shows; the server is not '
        'asked', (tester) async {
      final server = await _pump(tester, icon: 'milch');
      await pumpForAsking(tester);

      expect(_icon('milch'), findsOneWidget);
      expect(_letterSurface, findsNothing);
      expect(server.askedNames, isEmpty);
    });

    testWidgets('G1: no icon given: the letter "M", and the widget does not '
        'ask the server by itself', (tester) async {
      final server = await _pump(tester);
      await pumpForAsking(tester);

      expect(
        find.descendant(of: _letterSurface, matching: find.text('M')),
        findsOneWidget,
      );
      expect(server.requests, isEmpty);
    });

    testWidgets('G1: an icon that no drawing exists for: the letter "F"', (
      tester,
    ) async {
      await _pump(tester, name: 'Feta', icon: 'no-such-icon-of-this-set');

      expect(
        find.descendant(of: _letterSurface, matching: find.text('F')),
        findsOneWidget,
      );
      expect(
        find.byKey(AppItemPicture.iconKey('no-such-icon-of-this-set')),
        findsNothing,
      );
    });
  });

  group('G2: the drawing stands where the letter stood', () {
    for (final (label, icon, imageBytes) in [
      ('drawing', 'milch', null),
      ('letter', null, null),
      ('picture', null, _png),
    ]) {
      testWidgets('G2: a space that is not square (72 x 58): the $label '
          'fills it', (tester) async {
        await _pump(
          tester,
          icon: icon,
          imageBytes: imageBytes,
          size: 72,
          height: 58,
        );

        expect(tester.getSize(_picture), const Size(72, 58));
        if (icon != null) {
          final drawing = tester.getRect(_icon(icon));
          final box = tester.getRect(_picture);
          expect(
            drawing.center.dx,
            closeTo(box.center.dx, 1),
            reason: 'the drawing stands in the middle',
          );
          expect(drawing.center.dy, closeTo(box.center.dy, 1));
          expect(
            drawing.width,
            closeTo(drawing.height, 0.5),
            reason: 'the drawing is not distorted',
          );
          expect(box.contains(drawing.topLeft), isTrue);
          expect(box.contains(drawing.bottomRight), isTrue);
        }
      });
    }

    for (final (label, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('G2: $label theme: the icon and the letter fill the same '
          'size on the same calm surface', (tester) async {
        await _pump(tester, theme: theme);
        final letterSize = tester.getSize(_picture);
        final surface = _surfaceColors(tester);

        await _pump(tester, icon: 'milch', theme: theme);

        expect(_icon('milch'), findsOneWidget);
        expect(tester.getSize(_picture), letterSize);
        expect(letterSize, const Size(80, 80));
        expect(_surfaceColors(tester), surface);
        expect(
          surface,
          contains(theme.colorScheme.surfaceContainerHighest),
          reason: 'the surface-variant colour of B5',
        );
      });
    }
  });
}

/// The colours of the boxes inside the picture with a radius of 12.
Set<Color> _surfaceColors(WidgetTester tester) => {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _picture, matching: find.byType(DecoratedBox)),
  ))
    if (box.decoration case BoxDecoration(
      :final Color color,
      borderRadius: BorderRadius(topLeft: Radius(x: 12)),
    ))
      color,
};
