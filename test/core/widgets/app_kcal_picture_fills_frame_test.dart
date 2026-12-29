import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show ByteData;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../helpers/app_font_test_utils.dart';

// AppKcalPicture.fillsFrame is the piece at the side of a card (B36 of
// lib/features/cookbook_new/CRITERIA.md): it fills the height it is given,
// the bar sits at its bottom edge, and it has no round corners and no
// hairline of its own, because the card has them. Without kcal the picture
// takes the room of the bar too.

const _origin = Offset(20, 20);
const _red = Color(0xFFD32F2F);
const _magenta = Color(0xFFFF00FF);
const ValueKey<String> _pictureKey = ValueKey('fills-frame-picture');
final GlobalKey<State<StatefulWidget>> _boundaryKey = GlobalKey();

Future<void> _pump(
  WidgetTester tester, {
  required double height,
  String? kcal,
}) async {
  tester.view
    ..physicalSize = const Size(300, 400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: Scaffold(
        body: RepaintBoundary(
          key: _boundaryKey,
          child: ColoredBox(
            color: _magenta,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(left: _origin.dx, top: _origin.dy),
                child: SizedBox(
                  height: height,
                  child: AppKcalPicture.fillsFrame(
                    picture: const ColoredBox(
                      key: _pictureKey,
                      color: _red,
                      child: SizedBox.expand(),
                    ),
                    kcal: kcal,
                    width: 100,
                    barHeight: 24,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

typedef _Pixel = Color Function(double x, double y);

Future<_Pixel> _pixels(WidgetTester tester) async {
  final boundary =
      _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final shot = await tester.runAsync(() async {
    final image = await boundary.toImage();
    return (await image.toByteData(), image.width);
  });
  final (ByteData data, int width) = (shot!.$1!, shot.$2);
  Color pixel(double x, double y) {
    final i = (y.floor() * width + x.floor()) * 4;
    return Color.fromARGB(
      data.getUint8(i + 3),
      data.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
  }

  return pixel;
}

bool _same(Color a, Color b) =>
    (a.r * 255).round() == (b.r * 255).round() &&
    (a.g * 255).round() == (b.g * 255).round() &&
    (a.b * 255).round() == (b.b * 255).round();

void main() {
  setUpAll(loadAppFonts);

  testWidgets('with kcal it fills the given height, the bar at the bottom', (
    tester,
  ) async {
    await _pump(tester, height: 150, kcal: '351 kcal');

    final piece = tester.getRect(find.byType(AppKcalPicture));
    final bar = tester.getRect(find.byKey(AppKcalPicture.barKey));
    final picture = tester.getRect(find.byKey(_pictureKey));
    expect(piece.height, 150);
    expect(piece.width, greaterThanOrEqualTo(100));
    expect(bar.bottom, piece.bottom, reason: 'bar at the bottom edge');
    expect(bar.height, greaterThanOrEqualTo(24));
    expect(picture.top, piece.top);
    expect(picture.bottom, bar.top, reason: 'the picture takes the rest');
    expect(picture.width, piece.width);
  });

  testWidgets('without kcal the picture takes the whole height', (
    tester,
  ) async {
    await _pump(tester, height: 150);

    expect(find.byKey(AppKcalPicture.barKey), findsNothing);
    final piece = tester.getRect(find.byType(AppKcalPicture));
    final picture = tester.getRect(find.byKey(_pictureKey));
    expect(piece.height, 150);
    expect(picture, piece);
  });

  testWidgets('no round corners and no hairline of its own', (tester) async {
    await _pump(tester, height: 150, kcal: '351 kcal');
    final pixel = await _pixels(tester);

    final piece = tester.getRect(find.byType(AppKcalPicture));
    final bar = tester.getRect(find.byKey(AppKcalPicture.barKey));
    // The outer corners of the picture area show the picture.
    expect(_same(pixel(_origin.dx + 0.5, _origin.dy + 0.5), _red), isTrue);
    expect(_same(pixel(piece.right - 0.5, piece.top + 0.5), _red), isTrue);
    // No line along the edges, also just above the bar.
    expect(_same(pixel(piece.left + 0.5, bar.top - 0.5), _red), isTrue);
    expect(_same(pixel(piece.left + 0.5, piece.top + 40), _red), isTrue);
    // The lower corners of the bar are square, not cut away.
    expect(
      _same(pixel(piece.left + 0.5, piece.bottom - 0.5), _magenta),
      isFalse,
    );
    expect(
      _same(pixel(piece.right - 0.5, piece.bottom - 0.5), _magenta),
      isFalse,
    );
  });

  testWidgets('without kcal the lower corners are square too', (tester) async {
    await _pump(tester, height: 150);
    final pixel = await _pixels(tester);

    final piece = tester.getRect(find.byType(AppKcalPicture));
    expect(_same(pixel(piece.left + 0.5, piece.bottom - 0.5), _red), isTrue);
    expect(_same(pixel(piece.right - 0.5, piece.bottom - 0.5), _red), isTrue);
  });
}
