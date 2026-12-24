import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_custom_colors.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_item_icon_server.dart';

// Source: L1 to L7 in lib/core/widgets/CRITERIA.md (#940, #1062), at the
// widget `AppKcalPicture` (lib/core/widgets/app_kcal_picture.dart):
//   AppKcalPicture({required picture, kcal, required width, required
//   pictureHeight, required barHeight, required radius, readsKcal = true})
//   AppKcalPicture.barKey            lies on the bar
//   AppKcalPicture.widthFor(context, kcalTexts, {required barHeight})
//
// These tests look at what the user sees: where the picture and the bar lie,
// how big they are, whether the whole text stands on one line, and which
// corners are round (read from the painted pixels). They never ask how the
// piece is built.
//
// The screen is 400 x 800 at one device pixel per logical pixel, and the app
// font is loaded, or widths mean nothing.

const _screen = Size(400, 800);
const _origin = Offset(20, 20);
const _magenta = Color(0xFFFF00FF);
const List<ValueKey<String>> _tileKeys = [
  ValueKey('tile-0'),
  ValueKey('tile-1'),
  ValueKey('tile-2'),
  ValueKey('tile-3'),
];
const ValueKey<String> _pictureKey = ValueKey('picture-under-test');

/// The kinds of picture a caller gives (L1).
enum _Kind { photo, icon, letter, tile }

/// An opaque 8 x 4 picture, left half red and right half blue: a photo that is
/// not square, made once with the engine so every pixel is solid.
Uint8List? _photoBytes;

Future<Uint8List> _makePhoto(WidgetTester tester) async {
  final cached = _photoBytes;
  if (cached != null) return cached;
  final bytes = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawRect(
        const Rect.fromLTWH(0, 0, 4, 4),
        Paint()..color = const Color(0xFFD32F2F),
      )
      ..drawRect(
        const Rect.fromLTWH(4, 0, 4, 4),
        Paint()..color = const Color(0xFF1976D2),
      );
    final image = await recorder.endRecording().toImage(8, 4);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  _photoBytes = bytes;
  return bytes!;
}

Widget _pictureOf(_Kind kind, Uint8List photo) {
  switch (kind) {
    case _Kind.photo:
      return AppItemPicture(
        key: _pictureKey,
        name: 'Speisequark',
        imageBytes: photo,
        fillsFrame: true,
      );
    case _Kind.icon:
      return const AppItemPicture(
        key: _pictureKey,
        name: 'Milch',
        icon: 'milch',
        fillsFrame: true,
      );
    case _Kind.letter:
      return const AppItemPicture(
        key: _pictureKey,
        name: 'Brot',
        fillsFrame: true,
      );
    case _Kind.tile:
      return Column(
        key: _pictureKey,
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AppItemPicture(
                    key: _tileKeys[0],
                    name: 'Bohnen',
                    imageBytes: photo,
                    fillsFrame: true,
                  ),
                ),
                Expanded(
                  child: AppItemPicture(
                    key: _tileKeys[1],
                    name: 'Milch',
                    icon: 'milch',
                    fillsFrame: true,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AppItemPicture(
                    key: _tileKeys[2],
                    name: 'Reis',
                    fillsFrame: true,
                  ),
                ),
                Expanded(
                  child: AppItemPicture(
                    key: _tileKeys[3],
                    name: 'Zwiebel',
                    fillsFrame: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
  }
}

/// The painted screen, to read single pixels from.
class _Shot {
  new(this._data, this._width);

  final ByteData _data;
  final int _width;

  Color at(double x, double y) {
    final i = (y.floor() * _width + x.floor()) * 4;
    return Color.fromARGB(
      _data.getUint8(i + 3),
      _data.getUint8(i),
      _data.getUint8(i + 1),
      _data.getUint8(i + 2),
    );
  }
}

bool _same(Color a, Color b) =>
    (a.r * 255).round() == (b.r * 255).round() &&
    (a.g * 255).round() == (b.g * 255).round() &&
    (a.b * 255).round() == (b.b * 255).round();

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// What one test pumps.
class _Setup {
  new({
    required this.width,
    required this.pictureHeight,
    required this.barHeight,
    required this.radius,
    this.kcal,
    this.kind = _Kind.letter,
    this.scale = 1.0,
    this.readsKcal = true,
    ThemeData? theme,
    this.background,
  }) : theme = theme ?? AppTheme.light();

  final double width;
  final double pictureHeight;
  final double barHeight;
  final double radius;
  final String? kcal;
  final _Kind kind;
  final double scale;
  final bool readsKcal;
  final ThemeData theme;

  /// Fills the screen behind the piece; the page colour of the theme if null.
  final Color? background;
}

final GlobalKey<State<StatefulWidget>> _boundaryKey = GlobalKey();

Future<void> _pumpApp(
  WidgetTester tester, {
  required ThemeData theme,
  required double scale,
  required Widget Function(BuildContext context) body,
  Color? background,
}) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final server = FakeItemIconServer(answers: const {});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [itemIconHttpClientProvider.overrideWithValue(server.client)],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: RepaintBoundary(
            key: _boundaryKey,
            child: ColoredBox(
              color: background ?? theme.colorScheme.surface,
              child: SizedBox.expand(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: _origin.dx, top: _origin.dy),
                    child: Builder(builder: body),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  // The bytes of a photo are decoded outside of fake time.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _pump(WidgetTester tester, _Setup s) async {
  final photo = await _makePhoto(tester);
  await _pumpApp(
    tester,
    theme: s.theme,
    scale: s.scale,
    background: s.background,
    body: (context) => AppKcalPicture(
      picture: _pictureOf(s.kind, photo),
      kcal: s.kcal,
      width: s.width,
      pictureHeight: s.pictureHeight,
      barHeight: s.barHeight,
      radius: s.radius,
      readsKcal: s.readsKcal,
    ),
  );
}

Future<_Shot> _shot(WidgetTester tester) async {
  final boundary =
      _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    return (bytes!, image.width);
  });
  return _Shot(data!.$1, data.$2);
}

Finder get _piece => find.byType(AppKcalPicture);
Finder get _bar => find.byKey(AppKcalPicture.barKey);
Finder get _picture => find.byKey(_pictureKey);
Finder _text(String kcal) =>
    find.descendant(of: _piece, matching: find.text(kcal));

Rect _rect(WidgetTester tester, Finder f) => tester.getRect(f);

RenderParagraph _paragraph(WidgetTester tester, String kcal) =>
    tester.renderObject<RenderParagraph>(_text(kcal));

/// The whole text is there, on one line, not cut and not shortened.
void _expectWholeOneLine(WidgetTester tester, String kcal) {
  expect(_text(kcal), findsOneWidget, reason: 'the whole text "$kcal"');
  final paragraph = _paragraph(tester, kcal);
  // Two lines would be at least twice as high as the size of the letters.
  final shownSize = paragraph.textScaler.scale(paragraph.text.style!.fontSize!);
  expect(paragraph.size.height, lessThan(shownSize * 1.8), reason: 'one line');
  expect(paragraph.didExceedMaxLines, isFalse, reason: 'not cut');
  final text = tester.widget<Text>(_text(kcal));
  expect(text.overflow, isNot(TextOverflow.ellipsis), reason: 'no "…"');
  final bar = _rect(tester, _bar);
  final shown = _rect(tester, _text(kcal));
  expect(shown.left, greaterThanOrEqualTo(bar.left - 0.01));
  expect(shown.right, lessThanOrEqualTo(bar.right + 0.01));
  expect(shown.top, greaterThanOrEqualTo(bar.top - 0.01));
  expect(shown.bottom, lessThanOrEqualTo(bar.bottom + 0.01));
  expect(tester.takeException(), isNull, reason: 'no overflow');
}

TextStyle _styleOf(WidgetTester tester, String kcal) =>
    _paragraph(tester, kcal).text.style!;

void main() {
  setUpAll(loadAppFonts);

  // ------------------------------------------- L1: the picture fills its frame
  group('L1: a picture that fills its frame has no corners and no line of '
      'its own', () {
    Future<Uint8List> solid(WidgetTester tester) async {
      final bytes = await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawRect(
          const Rect.fromLTWH(0, 0, 4, 4),
          Paint()..color = const Color(0xFFD32F2F),
        );
        final image = await recorder.endRecording().toImage(4, 4);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      return bytes!;
    }

    Widget pictureOf(_Kind kind, Uint8List photo) => switch (kind) {
      _Kind.photo => AppItemPicture(
        key: _pictureKey,
        name: 'Speisequark',
        imageBytes: photo,
        fillsFrame: true,
      ),
      _Kind.icon => const AppItemPicture(
        key: _pictureKey,
        name: 'Milch',
        icon: 'milch',
        fillsFrame: true,
      ),
      _ => const AppItemPicture(
        key: _pictureKey,
        name: 'Brot',
        fillsFrame: true,
      ),
    };

    const measures = [
      (54.0, 36.0, 18.0, 10.0, 'list'),
      (112.0, 88.0, 28.0, 16.0, 'head'),
    ];
    final themes = {'light': AppTheme.light, 'dark': AppTheme.dark};
    for (final kind in [_Kind.photo, _Kind.icon, _Kind.letter]) {
      for (final (w, p, b, r, use) in measures) {
        for (final MapEntry(key: themeName, value: build) in themes.entries) {
          testWidgets(
            'L1: ${kind.name}, $use $w x $p + $b, $themeName: the lower '
            'corners of the picture area, 1 dp above the bar and 1 dp from the '
            'edge, have the colour of the middle of the lower edge',
            (tester) async {
              final photo = await solid(tester);
              await _pumpApp(
                tester,
                theme: build(),
                scale: 1,
                body: (context) => AppKcalPicture(
                  picture: pictureOf(kind, photo),
                  kcal: '154 kcal',
                  width: w,
                  pictureHeight: p,
                  barHeight: b,
                  radius: r,
                ),
              );
              final shot = await _shot(tester);
              final picture = _rect(tester, _picture);
              final y = picture.bottom - 1;
              final middle = shot.at(picture.center.dx, y);
              if (kind == _Kind.photo) {
                expect(_same(middle, const Color(0xFFD32F2F)), isTrue);
              }
              expect(
                _same(shot.at(picture.left + 1, y), middle),
                isTrue,
                reason: 'lower left corner',
              );
              expect(
                // The outermost column has the hairline of the piece.
                _same(shot.at(picture.right - 1.5, y), middle),
                isTrue,
                reason: 'lower right corner',
              );
            },
          );

          testWidgets(
            'L1: ${kind.name}, $use $w x $p + $b, $themeName, no kcal: round '
            'outside, no second line inside',
            (tester) async {
              final photo = await solid(tester);
              await _pumpApp(
                tester,
                theme: build(),
                scale: 1,
                background: _magenta,
                body: (context) => AppKcalPicture(
                  picture: pictureOf(kind, photo),
                  width: w,
                  pictureHeight: p,
                  barHeight: b,
                  radius: r,
                ),
              );
              final shot = await _shot(tester);
              final piece = _rect(tester, _piece);
              expect(
                _same(shot.at(piece.left + 0.5, piece.top + 0.5), _magenta),
                isTrue,
                reason: 'round outside',
              );
              final reference = shot.at(piece.center.dx, piece.bottom - 1.5);
              for (final point in [
                Offset(piece.left + 1.5, piece.center.dy),
                Offset(piece.right - 1.5, piece.center.dy),
                Offset(piece.center.dx, piece.top + 1.5),
              ]) {
                expect(
                  _same(shot.at(point.dx, point.dy), reference),
                  isTrue,
                  reason: 'no line at $point',
                );
              }
            },
          );
        }
      }
    }
  });

  group('L1: the hairline along the outer shape of the picture area', () {
    final themes = {'light': AppTheme.light, 'dark': AppTheme.dark};
    const measures = [
      (54.0, 36.0, 18.0, 10.0, 'list'),
      (112.0, 88.0, 28.0, 16.0, 'head'),
    ];
    for (final kind in _Kind.values) {
      for (final (w, p, b, r, use) in measures) {
        for (final MapEntry(key: themeName, value: build) in themes.entries) {
          testWidgets('L1: ${kind.name}, $use, $themeName, with a bar: a line '
              'at the top, left and right of the picture area, none above or '
              'around the bar', (tester) async {
            final theme = build();
            final line = theme.colorScheme.outlineVariant;
            final barColor = theme.colorScheme.onSurface;
            await _pump(
              tester,
              _Setup(
                width: w,
                pictureHeight: p,
                barHeight: b,
                radius: r,
                kcal: '154 kcal',
                kind: kind,
                theme: theme,
                background: _magenta,
              ),
            );
            final shot = await _shot(tester);
            final picture = _rect(tester, _picture);
            final bar = _rect(tester, _bar);
            bool isLine(double x, double y) => _same(shot.at(x, y), line);
            // Below the corners and off the middle, where the tiles meet.
            final y = picture.top + picture.height * 0.6;
            final x = picture.left + picture.width / 4;

            expect(isLine(picture.left + 0.5, y), isTrue, reason: 'left');
            expect(isLine(picture.right - 0.5, y), isTrue, reason: 'right');
            expect(isLine(x, picture.top + 0.5), isTrue, reason: 'top');
            // Down to the bar, so the edge to it stays straight.
            expect(isLine(picture.left + 0.5, picture.bottom - 0.5), isTrue);
            expect(isLine(picture.right - 0.5, picture.bottom - 0.5), isTrue);
            // It follows the round corner instead of being cut off by it.
            final arc = r - (r - 0.5) * 0.7071;
            expect(
              _same(
                shot.at(picture.left + arc, picture.top + arc),
                shot.at(picture.left + arc + 3, picture.top + arc + 3),
              ),
              isFalse,
              reason: 'round corner',
            );
            // One dp wide.
            expect(isLine(picture.left + 1.5, y), isFalse, reason: 'thin');

            expect(
              isLine(x, picture.bottom - 0.5),
              isFalse,
              reason: 'no line between picture and bar',
            );
            for (final point in [
              Offset(x, bar.top + 0.5),
              Offset(bar.left + 0.5, bar.top + 2),
              Offset(bar.right - 0.5, bar.top + 2),
              Offset(x, bar.bottom - 0.5),
            ]) {
              expect(
                _same(shot.at(point.dx, point.dy), barColor),
                isTrue,
                reason: 'no line around the bar at $point',
              );
            }
          });

          testWidgets('L1: ${kind.name}, $use, $themeName, no kcal: the line '
              'all around', (tester) async {
            final theme = build();
            final line = theme.colorScheme.outlineVariant;
            await _pump(
              tester,
              _Setup(
                width: w,
                pictureHeight: p,
                barHeight: b,
                radius: r,
                kind: kind,
                theme: theme,
              ),
            );
            final shot = await _shot(tester);
            final picture = _rect(tester, _picture);
            final y = picture.top + picture.height / 4;
            final x = picture.left + picture.width / 4;

            for (final point in [
              Offset(picture.left + 0.5, y),
              Offset(picture.right - 0.5, y),
              Offset(x, picture.top + 0.5),
              Offset(x, picture.bottom - 0.5),
            ]) {
              expect(
                _same(shot.at(point.dx, point.dy), line),
                isTrue,
                reason: 'line at $point',
              );
            }
          });
        }
      }
    }
  });

  // ---------------------------------------------------------------- L1
  group('L1: picture on top, the bar directly below, one shape', () {
    const rows = [
      (_Kind.photo, '68 kcal', 'photo of "Speisequark"'),
      (_Kind.icon, '58 kcal', 'the drawn icon'),
      (_Kind.letter, '154 kcal', 'the letter on its calm surface'),
      (_Kind.tile, '157 kcal', 'the tile of four'),
    ];
    for (final (kind, kcal, label) in rows) {
      testWidgets('L1: $label, "$kcal": picture over the full width, the bar '
          'directly below it, no gap', (tester) async {
        await _pump(
          tester,
          _Setup(
            width: 54,
            pictureHeight: 36,
            barHeight: 18,
            radius: 10,
            kcal: kcal,
            kind: kind,
          ),
        );

        final piece = _rect(tester, _piece);
        final picture = _rect(tester, _picture);
        final bar = _rect(tester, _bar);
        expect(picture.left, piece.left);
        expect(picture.width, 54, reason: 'the full width');
        expect(picture.top, piece.top, reason: 'picture on top');
        expect(picture.height, 36, reason: 'the bar covers none of it');
        expect(bar.top, picture.bottom, reason: 'no gap');
        expect(bar.left, piece.left);
        expect(bar.width, 54);
        expect(bar.height, 18);
        expect(piece.bottom, bar.bottom);
        expect(_text(kcal), findsOneWidget);
        // The text lies on the bar, not on the picture.
        expect(_rect(tester, _text(kcal)).top, greaterThanOrEqualTo(bar.top));
      });
    }

    testWidgets('L1: the tile of four lies inside the picture area, above the '
        'bar', (tester) async {
      await _pump(
        tester,
        _Setup(
          width: 54,
          pictureHeight: 36,
          barHeight: 18,
          radius: 10,
          kcal: '157 kcal',
          kind: _Kind.tile,
        ),
      );

      final picture = _rect(tester, _picture);
      final bar = _rect(tester, _bar);
      for (final key in _tileKeys) {
        final tile = _rect(tester, find.byKey(key));
        expect(tile.left, greaterThanOrEqualTo(picture.left));
        expect(tile.right, lessThanOrEqualTo(picture.right));
        expect(tile.top, greaterThanOrEqualTo(picture.top));
        expect(tile.bottom, lessThanOrEqualTo(bar.top));
      }
      expect(_rect(tester, find.byKey(_tileKeys[0])).topLeft, picture.topLeft);
      expect(
        _rect(tester, find.byKey(_tileKeys[3])).bottomRight,
        picture.bottomRight,
      );
    });

    testWidgets('L1: a photo is cut to fill the picture area, not shown '
        'small with a border', (tester) async {
      await _pump(
        tester,
        _Setup(
          width: 54,
          pictureHeight: 36,
          barHeight: 18,
          radius: 10,
          kcal: '68 kcal',
          kind: _Kind.photo,
        ),
      );

      final picture = _rect(tester, _picture);
      final image = find.descendant(of: _picture, matching: find.byType(Image));
      expect(image, findsOneWidget);
      expect(_rect(tester, image), picture, reason: 'fills the whole area');
      expect(tester.widget<Image>(image).fit, BoxFit.cover);
    });

    for (final kind in [_Kind.photo, _Kind.letter, _Kind.icon]) {
      testWidgets('L1: ${kind.name} with a bar: outer corners round, the line '
          'between picture and bar straight', (tester) async {
        await _pump(
          tester,
          _Setup(
            width: 54,
            pictureHeight: 36,
            barHeight: 18,
            radius: 10,
            kcal: '154 kcal',
            kind: kind,
            background: _magenta,
          ),
        );
        final shot = await _shot(tester);
        final piece = _rect(tester, _piece);
        final bar = _rect(tester, _bar);

        bool isBackground(double dx, double dy) =>
            _same(shot.at(piece.left + dx, piece.top + dy), _magenta);

        // Outer corners: round, so the very corner shows the page.
        expect(isBackground(0.5, 0.5), isTrue, reason: 'top left round');
        expect(isBackground(53.5, 0.5), isTrue, reason: 'top right round');
        expect(isBackground(0.5, 53.5), isTrue, reason: 'bottom left round');
        expect(isBackground(53.5, 53.5), isTrue, reason: 'bottom right round');
        // Straight line: just above and just below it the piece reaches the
        // left and right edge.
        for (final dy in [bar.top - piece.top - 1, bar.top - piece.top + 0.5]) {
          expect(isBackground(0.5, dy), isFalse, reason: 'left edge at $dy');
          expect(isBackground(53.5, dy), isFalse, reason: 'right edge at $dy');
        }
        // The piece is there along its sides.
        expect(isBackground(27, 0.5), isFalse);
        expect(isBackground(27, 53.5), isFalse);
      });
    }
  });

  // ---------------------------------------------------------------- L2
  group('L2: without a kcal text there is no bar', () {
    testWidgets('L2: 54 wide, 36 + 18, corners 10, "58 kcal": picture 54 x 36, '
        'bar 54 x 18', (tester) async {
      await _pump(
        tester,
        _Setup(
          width: 54,
          pictureHeight: 36,
          barHeight: 18,
          radius: 10,
          kcal: '58 kcal',
        ),
      );

      expect(_rect(tester, _picture).size, const Size(54, 36));
      expect(_rect(tester, _bar).size, const Size(54, 18));
    });

    const rows = [
      (54.0, 36.0, 18.0, 10.0, 54.0, 54.0),
      (112.0, 88.0, 28.0, 16.0, 112.0, 116.0),
    ];
    for (final (w, p, b, r, outW, outH) in rows) {
      testWidgets('L2: $w wide, $p + $b, corners $r, no kcal: picture '
          '$outW x $outH, round all around, no bar', (tester) async {
        await _pump(
          tester,
          _Setup(
            width: w,
            pictureHeight: p,
            barHeight: b,
            radius: r,
            background: _magenta,
          ),
        );

        expect(_bar, findsNothing, reason: 'no empty bar');
        expect(find.textContaining('kcal'), findsNothing);
        expect(_rect(tester, _piece).size, Size(outW, outH));
        expect(_rect(tester, _picture).size, Size(outW, outH));

        final shot = await _shot(tester);
        final piece = _rect(tester, _piece);
        bool isBackground(double dx, double dy) =>
            _same(shot.at(piece.left + dx, piece.top + dy), _magenta);
        expect(isBackground(0.5, 0.5), isTrue);
        expect(isBackground(outW - 0.5, 0.5), isTrue);
        expect(isBackground(0.5, outH - 0.5), isTrue);
        expect(isBackground(outW - 0.5, outH - 0.5), isTrue);
        expect(isBackground(outW / 2, outH / 2), isFalse);
      });
    }

    for (final bad in ['– kcal', '0 kcal']) {
      testWidgets('L2: without a value never "$bad"', (tester) async {
        await _pump(
          tester,
          _Setup(width: 54, pictureHeight: 36, barHeight: 18, radius: 10),
        );
        expect(find.text(bad), findsNothing);
        expect(find.textContaining('kcal'), findsNothing);
      });
    }
  });

  // ---------------------------------------------------------------- L3
  group('L3: the caller sets the measures', () {
    const rows = [
      (54.0, 36.0, 18.0, 10.0, '154 kcal', 11.0, 'search row'),
      (112.0, 88.0, 28.0, 16.0, '170 kcal', 17.0, 'head of the eat page'),
    ];
    for (final (w, p, b, r, kcal, sp, label) in rows) {
      testWidgets('L3: $label: $w wide, $p + $b, corners $r, bold text of '
          'about $sp sp, in the middle of the bar on one line', (tester) async {
        await _pump(
          tester,
          _Setup(
            width: w,
            pictureHeight: p,
            barHeight: b,
            radius: r,
            kcal: kcal,
          ),
        );

        expect(_rect(tester, _piece).size, Size(w, p + b));
        expect(_rect(tester, _picture).size, Size(w, p));
        expect(_rect(tester, _bar).size, Size(w, b));

        final style = _styleOf(tester, kcal);
        expect(style.fontSize, closeTo(sp, 1.0), reason: 'about $sp sp');
        expect(
          style.fontWeight!.value,
          greaterThanOrEqualTo(FontWeight.w700.value),
          reason: 'bold',
        );
        _expectWholeOneLine(tester, kcal);
        final bar = _rect(tester, _bar);
        final shown = _rect(tester, _text(kcal));
        expect((shown.center.dx - bar.center.dx).abs(), lessThan(1.0));
        expect((shown.center.dy - bar.center.dy).abs(), lessThan(1.5));
      });
    }
  });

  // ---------------------------------------------------------------- L4
  group('L4: the colours of the bar come from the theme', () {
    final ownLight = AppCustomColors.copyOf(AppTheme.light())
        .withColor(AppCustomColor.paper, const Color(0xFFFFF3C4))
        .withColor(AppCustomColor.ink, const Color(0xFF1B2A4A));
    final ownDark = AppCustomColors.copyOf(AppTheme.dark())
        .withColor(AppCustomColor.paper, const Color(0xFF10233F))
        .withColor(AppCustomColor.ink, const Color(0xFFF2E6B8));
    final themes = <String, ThemeData Function()>{
      'dark (app default)': AppTheme.dark,
      'light': AppTheme.light,
      'own colours, light base': () => AppTheme.custom(ownLight),
      'own colours, dark base': () => AppTheme.custom(ownDark),
    };
    for (final MapEntry(key: name, value: build) in themes.entries) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('L4: $name, text size $scale: bar in the text colour, '
            'text in the background colour, contrast at least 4.5', (
          tester,
        ) async {
          final theme = build();
          await _pump(
            tester,
            _Setup(
              width: 54,
              pictureHeight: 36,
              barHeight: 18,
              radius: 10,
              kcal: '154 kcal',
              scale: scale,
              theme: theme,
            ),
          );
          final shot = await _shot(tester);
          final bar = _rect(tester, _bar);
          // Just under the top edge of the bar, above every letter.
          final barColor = shot.at(bar.center.dx, bar.top + 1);
          final textColor = _styleOf(tester, '154 kcal').color!;

          expect(
            _same(barColor, theme.colorScheme.onSurface),
            isTrue,
            reason: 'bar has the theme text colour, got $barColor',
          );
          expect(
            _same(textColor, theme.colorScheme.surface),
            isTrue,
            reason: 'text has the page background colour, got $textColor',
          );
          expect(_contrast(barColor, textColor), greaterThanOrEqualTo(4.5));
        });
      }
    }

    testWidgets('L4: in the dark theme the bar is light with dark text, in '
        'the light theme dark with light text', (tester) async {
      for (final (theme, barLight) in [
        (AppTheme.dark(), true),
        (AppTheme.light(), false),
      ]) {
        await _pump(
          tester,
          _Setup(
            width: 54,
            pictureHeight: 36,
            barHeight: 18,
            radius: 10,
            kcal: '154 kcal',
            theme: theme,
          ),
        );
        final shot = await _shot(tester);
        final bar = _rect(tester, _bar);
        final barColor = shot.at(bar.center.dx, bar.top + 1);
        final textColor = _styleOf(tester, '154 kcal').color!;
        expect(barColor.computeLuminance() > 0.5, barLight);
        expect(textColor.computeLuminance() > 0.5, !barLight);
      }
    });
  });

  // ---------------------------------------------------------------- L5
  group('L5: at large text the bar grows and the text stays whole', () {
    testWidgets('L5: text size 1.0, 54 wide, 36 + 18, "154 kcal": one line, '
        'whole, bar 18 high', (tester) async {
      await _pump(
        tester,
        _Setup(
          width: 54,
          pictureHeight: 36,
          barHeight: 18,
          radius: 10,
          kcal: '154 kcal',
        ),
      );

      _expectWholeOneLine(tester, '154 kcal');
      expect(_rect(tester, _bar).height, 18);
      expect(_rect(tester, _piece).width, 54);
    });

    testWidgets('L5: text size 2.0, 54 wide, 36 + 18, "154 kcal": one line, '
        'whole, bar higher than 18, the piece wider where needed', (
      tester,
    ) async {
      await _pump(
        tester,
        _Setup(
          width: 54,
          pictureHeight: 36,
          barHeight: 18,
          radius: 10,
          kcal: '154 kcal',
          scale: 2,
        ),
      );

      _expectWholeOneLine(tester, '154 kcal');
      final bar = _rect(tester, _bar);
      final picture = _rect(tester, _picture);
      final piece = _rect(tester, _piece);
      expect(bar.height, greaterThan(18));
      expect(
        _rect(tester, _text('154 kcal')).height,
        lessThanOrEqualTo(bar.height),
      );
      expect(piece.width, greaterThan(54), reason: 'wider so the text fits');
      expect(picture.height, 36, reason: 'the picture keeps its height');
      expect(picture.width, piece.width);
      expect(bar.width, piece.width);
      expect(bar.top, picture.bottom);
    });

    testWidgets('L5: text size 2.0, 112 wide, 88 + 28, "3.480 kcal": one line, '
        'whole', (tester) async {
      await _pump(
        tester,
        _Setup(
          width: 112,
          pictureHeight: 88,
          barHeight: 28,
          radius: 16,
          kcal: '3.480 kcal',
          scale: 2,
        ),
      );

      _expectWholeOneLine(tester, '3.480 kcal');
      expect(_rect(tester, _picture).height, 88);
      expect(_rect(tester, _bar).height, greaterThanOrEqualTo(28));
      expect(_rect(tester, _piece).width, greaterThanOrEqualTo(112));
      expect(find.textContaining('…'), findsNothing);
    });
  });

  // ---------------------------------------------------------------- L6
  group('L6: one width for all pieces of a list', () {
    Future<List<double>> widths(
      WidgetTester tester,
      List<List<String>> lists, {
      double scale = 1.0,
    }) async {
      final out = <double>[];
      await _pumpApp(
        tester,
        theme: AppTheme.light(),
        scale: scale,
        body: (context) {
          for (final texts in lists) {
            out.add(AppKcalPicture.widthFor(context, texts, barHeight: 18));
          }
          return const SizedBox.shrink();
        },
      );
      return out;
    }

    testWidgets('L6: "58 kcal", "154 kcal", "900 kcal": the width for the '
        'longest, about 54', (tester) async {
      final w = await widths(tester, [
        ['58 kcal', '154 kcal', '900 kcal'],
        ['58 kcal'],
        ['154 kcal'],
        ['900 kcal'],
        ['900 kcal', '154 kcal', '58 kcal'],
      ]);
      final all = w[0];
      expect(all, inInclusiveRange(50, 58), reason: 'about 54');
      expect(
        all,
        [w[1], w[2], w[3]].reduce((a, b) => a > b ? a : b),
        reason: 'the width for the longest text',
      );
      expect(w[4], all, reason: 'the order does not matter');
    });

    testWidgets('L6: "58 kcal", "3.480 kcal": the width for "3.480 kcal", '
        'about 64', (tester) async {
      final w = await widths(tester, [
        ['58 kcal', '3.480 kcal'],
        ['3.480 kcal'],
        ['58 kcal', '154 kcal', '900 kcal'],
      ]);
      expect(w[0], inInclusiveRange(60, 68), reason: 'about 64');
      expect(w[0], w[1]);
      expect(w[0], greaterThan(w[2]));
    });

    testWidgets('L6: the longest text fits with room on both sides, at both '
        'text sizes', (tester) async {
      for (final scale in [1.0, 2.0]) {
        late double width;
        await _pumpApp(
          tester,
          theme: AppTheme.light(),
          scale: scale,
          body: (context) {
            width = AppKcalPicture.widthFor(context, const [
              '58 kcal',
              '3.480 kcal',
            ], barHeight: 18);
            return AppKcalPicture(
              picture: const AppItemPicture(key: _pictureKey, name: 'Brot'),
              kcal: '3.480 kcal',
              width: width,
              pictureHeight: 36,
              barHeight: 18,
              radius: 10,
            );
          },
        );
        _expectWholeOneLine(tester, '3.480 kcal');
        final bar = _rect(tester, _bar);
        final shown = _rect(tester, _text('3.480 kcal'));
        expect(_rect(tester, _piece).width, width);
        expect(
          shown.left - bar.left,
          greaterThanOrEqualTo(2),
          reason: '$scale',
        );
        expect(bar.right - shown.right, greaterThanOrEqualTo(2));
      }
    });

    testWidgets('L6: every piece of a list has the width of the longest text, '
        'also the one without a bar', (tester) async {
      await _pumpApp(
        tester,
        theme: AppTheme.light(),
        scale: 1,
        body: (context) {
          final width = AppKcalPicture.widthFor(context, const [
            '58 kcal',
            '3.480 kcal',
          ], barHeight: 18);
          Widget piece(int i, String? kcal) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppKcalPicture(
              picture: AppItemPicture(key: ValueKey('p$i'), name: 'Brot'),
              kcal: kcal,
              width: width,
              pictureHeight: 36,
              barHeight: 18,
              radius: 10,
            ),
          );
          return Column(
            children: [
              piece(0, '58 kcal'),
              piece(1, null),
              piece(2, '3.480 kcal'),
            ],
          );
        },
      );

      final pieces = tester.widgetList(_piece).length;
      expect(pieces, 3);
      final widthsOf = [
        for (var i = 0; i < 3; i++) tester.getSize(_piece.at(i)).width,
      ];
      expect(widthsOf.toSet().length, 1, reason: 'all in one width');
      expect(widthsOf.first, inInclusiveRange(60, 68));
      // The one without kcal keeps the height of the others (L2).
      expect(tester.getSize(_piece.at(1)).height, 54);
      expect(tester.getSize(_piece.at(0)).height, 54);
    });

    testWidgets('L6: "58 kcal" and a food without kcal: the width for '
        '"58 kcal", the one without a bar as wide', (tester) async {
      late double width;
      await _pumpApp(
        tester,
        theme: AppTheme.light(),
        scale: 1,
        body: (context) {
          width = AppKcalPicture.widthFor(context, const [
            '58 kcal',
          ], barHeight: 18);
          return Column(
            children: [
              AppKcalPicture(
                picture: const AppItemPicture(name: 'Brot'),
                kcal: '58 kcal',
                width: width,
                pictureHeight: 36,
                barHeight: 18,
                radius: 10,
              ),
              AppKcalPicture(
                picture: const AppItemPicture(name: 'Salz'),
                width: width,
                pictureHeight: 36,
                barHeight: 18,
                radius: 10,
              ),
            ],
          );
        },
      );

      expect(tester.getSize(_piece.at(0)).width, width);
      expect(tester.getSize(_piece.at(1)).width, width);
      _expectWholeOneLine(tester, '58 kcal');
      final bar = _rect(tester, _bar);
      final shown = _rect(tester, _text('58 kcal'));
      expect(shown.left - bar.left, greaterThanOrEqualTo(2));
      expect(bar.right - shown.right, greaterThanOrEqualTo(2));
    });

    testWidgets('L6: a single piece (the head) takes the width it is given', (
      tester,
    ) async {
      await _pump(
        tester,
        _Setup(
          width: 112,
          pictureHeight: 88,
          barHeight: 28,
          radius: 16,
          kcal: '170 kcal',
        ),
      );
      expect(_rect(tester, _piece).width, 112);
    });
  });

  // ---------------------------------------------------------------- L7
  group('L7: the screen reader reads the kcal, not the picture', () {
    testWidgets('L7: head of the eat page, "170 kcal": the piece reads '
        '"170 kcal", not the picture', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _Setup(
          width: 112,
          pictureHeight: 88,
          barHeight: 28,
          radius: 16,
          kcal: '170 kcal',
        ),
      );

      expect(find.bySemanticsLabel('170 kcal'), findsOneWidget);
      expect(find.bySemanticsLabel('B'), findsNothing, reason: 'the letter');
      semantics.dispose();
    });

    testWidgets('L7: a search row that reads its whole row: the piece reads '
        'nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _Setup(
          width: 54,
          pictureHeight: 36,
          barHeight: 18,
          radius: 10,
          kcal: '58 kcal',
          readsKcal: false,
        ),
      );

      expect(find.bySemanticsLabel(RegExp('kcal')), findsNothing);
      expect(find.bySemanticsLabel('B'), findsNothing);
      // The text is still on the screen.
      expect(_text('58 kcal'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('L7: a piece without a kcal text reads nothing', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _Setup(width: 54, pictureHeight: 36, barHeight: 18, radius: 10),
      );

      expect(find.bySemanticsLabel(RegExp('kcal')), findsNothing);
      expect(find.bySemanticsLabel('B'), findsNothing);
      semantics.dispose();
    });
  });
}
