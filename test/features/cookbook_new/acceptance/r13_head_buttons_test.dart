// R13: "Zurück", the heart, "Planen" and "⋯" on the photo of the recipe page
// stay readable (contrast of at least 4.5 : 1 to what stands directly behind
// them, measured as B16 measures name and source), read by a screen reader
// from left to right, have a touch area of 48 x 48 dp, and stay whole at text
// size 2.0 on a phone 320 dp wide: the three at the right move as one group
// into a second row, the name shows in full, nothing overlaps.
//
// Keys the builder must give: `recipe-hero`, `recipe-favorite`,
// `recipe-plan`, `recipe-menu`; "Zurück" is found by its tooltip.
//
// Red for the right reason today: no heart and no "Planen" stand on the
// photo.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'recipe_page_harness.dart';

const _assetId = 'photo-1';
const _name = 'Ägyptisches Koshari mit Linsen und Röstzwiebeln';
const _link = 'https://www.chefkoch.de/rezepte/12345';

final Finder _heart = find.byKey(key('recipe-favorite'));
final Finder _plan = find.byKey(key('recipe-plan'));
final Finder _menu = find.byKey(key('recipe-menu'));
final Finder _hero = find.byKey(key('recipe-hero'));
final Finder _back = find.byTooltip('Zurück');

Future<Uint8List> _photo(void Function(Canvas canvas, Size size) paint) async {
  const size = Size(400, 400);
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder), size);
  final image = await recorder.endRecording().toImage(400, 400);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

final _photos = <String, void Function(Canvas, Size)?>{
  'a light photo': (canvas, size) =>
      canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white),
  'a dark photo': (canvas, size) =>
      canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black),
  'a busy photo': (canvas, size) {
    final paint = Paint();
    const cell = 10.0;
    for (var y = 0; y < size.height / cell; y++) {
      for (var x = 0; x < size.width / cell; x++) {
        paint.color = (x + y).isEven ? Colors.white : Colors.black;
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
      }
    }
  },
  // No photo: the picture of BI1 (the AI picture, else the heaviest
  // ingredients, else the letter) stands there.
  'no own photo': null,
};

double _luminance(Color color) {
  double channel(double value) => value <= 0.03928
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final high = math.max(_luminance(a), _luminance(b));
  final low = math.min(_luminance(a), _luminance(b));
  return (high + 0.05) / (low + 0.05);
}

Future<ShownApp> _household(
  WidgetTester tester, {
  Uint8List? photo,
  bool hasEstimate = true,
}) async {
  final shopping = FakeShoppingListRepository();
  addTearDown(shopping.dispose);
  return (await tester.runAsync(
    () => ShownApp.open(
      recipes: [
        pageOriginal(hasEstimate: hasEstimate).copyWith(
          name: _name,
          recipeUrl: _link,
          imageAssetId: photo == null ? null : _assetId,
        ),
      ],
      extraOverrides: <Override>[
        appVersionProvider.overrideWith((ref) async => '3.12.0+1'),
        shoppingListRepositoryProvider.overrideWithValue(shopping),
        if (photo != null)
          localImageBytesProvider.overrideWith((ref, image) async => photo),
      ],
    ),
  ))!;
}

/// The ink of what [finder] shows: the colour of its text, or of its icon.
Color _ink(Finder finder) {
  final element = finder.evaluate().first;
  final widget = element.widget;
  if (widget is RichText) return widget.text.style?.color ?? Colors.black;
  if (widget is Icon) {
    return widget.color ?? IconTheme.of(element).color ?? Colors.black;
  }
  throw StateError('No ink in $widget');
}

void main() {
  setUpAll(loadRealFonts);

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: kind, value: paint) in _photos.entries) {
      testWidgets('R13: on $kind in ${brightness.name} mode "Zurück", the '
          'heart, "Planen" and "⋯" have a contrast of 4.5 : 1', (tester) async {
        final bytes = paint == null
            ? null
            : (await tester.runAsync(() => _photo(paint)))!;
        final app = await _household(tester, photo: bytes);
        await showPage(tester, app, brightness: brightness);
        // The picture needs a moment to decode.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(milliseconds: 100));

        final inks = <String, Finder>{
          'Zurück': find.descendant(of: _back, matching: find.byType(Icon)),
          'the heart': find.descendant(of: _heart, matching: find.byType(Icon)),
          'the icon of "Planen"': find.descendant(
            of: _plan,
            matching: find.byType(Icon),
          ),
          'the word "Planen"': txt('Planen', within: _plan),
          '"⋯"': find.descendant(of: _menu, matching: find.byType(Icon)),
        };
        for (final MapEntry(key: label, value: finder) in inks.entries) {
          expect(finder, findsOneWidget, reason: label);
        }

        final boundary = tester
            .renderObjectList<RenderRepaintBoundary>(
              find.byType(RepaintBoundary),
            )
            .reduce(
              (a, b) =>
                  a.size.width * a.size.height >= b.size.width * b.size.height
                  ? a
                  : b,
            );
        final image = (await tester.runAsync(boundary.toImage))!;
        final raw = (await tester.runAsync(image.toByteData))!;
        final origin = boundary.localToGlobal(Offset.zero);
        Color pixel(int x, int y) {
          final at =
              ((y - origin.dy.round()) * image.width +
                  (x - origin.dx.round())) *
              4;
          return Color.fromARGB(
            raw.getUint8(at + 3),
            raw.getUint8(at),
            raw.getUint8(at + 1),
            raw.getUint8(at + 2),
          );
        }

        final rects = [
          for (final finder in inks.values) tester.getRect(finder),
        ];
        for (final MapEntry(key: label, value: finder) in inks.entries) {
          final rect = tester.getRect(finder);
          final ink = _ink(finder);
          var worst = double.infinity;
          void sample(int x, int y) {
            if (rects.any(
              (other) => other.inflate(0.5).contains(Offset(x + .5, y + .5)),
            )) {
              return;
            }
            final behind = pixel(x, y);
            worst = math.min(
              worst,
              _contrast(Color.alphaBlend(ink, behind), behind),
            );
          }

          for (var x = rect.left.floor() - 1; x <= rect.right.ceil(); x++) {
            sample(x, rect.top.floor() - 1);
            sample(x, rect.bottom.ceil());
          }
          for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
            sample(rect.left.floor() - 1, y);
            sample(rect.right.ceil(), y);
          }
          expect(
            worst,
            greaterThanOrEqualTo(4.5),
            reason: '$label on $kind, ${brightness.name} mode.',
          );
        }
      });
    }
  }

  testWidgets('R13: a screen reader reads, from left to right, "Zurück", '
      '"Favorit" with its state, "Planen", "Mehr"', (tester) async {
    final handle = tester.ensureSemantics();
    await openRecipePage(tester);

    String label(Finder finder) => tester.getSemantics(finder).label;
    expect(label(_back), contains('Zurück'));
    expect(label(_heart), contains('Favorit'));
    expect(
      tester.getSemantics(_heart).flagsCollection.isToggled,
      isNot(Tristate.none),
      reason: 'it reads on / off',
    );
    expect(label(_plan), contains('Planen'));
    expect(label(_menu), contains('Mehr'));
    final xs = [
      for (final part in [_back, _heart, _plan, _menu])
        tester.getCenter(part).dx,
    ];
    expect(xs, [...xs]..sort());
    handle.dispose();
  });

  testWidgets('R13/P3: "Planen" reads as not available while it is locked', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await _household(tester, hasEstimate: false);
    app.estimates.hold();
    await showPage(tester, app);

    expect(
      tester.getSemantics(_plan).flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    app.estimates.release();
    await settlePage(tester);
    handle.dispose();
  });

  testWidgets('R13: each of the four has a touch area of at least 48 x 48 dp', (
    tester,
  ) async {
    await openRecipePage(tester);

    for (final part in [_back, _heart, _plan, _menu]) {
      final size = tester.getSize(part);
      expect(size.width, greaterThanOrEqualTo(48), reason: '$part');
      expect(size.height, greaterThanOrEqualTo(48), reason: '$part');
    }
  });

  testWidgets('R13: at text size 1.0 on 360 dp the four buttons stand in one '
      'row', (tester) async {
    await openRecipePage(tester, width: 360);

    final ys = [
      for (final part in [_back, _heart, _plan, _menu])
        tester.getCenter(part).dy,
    ];
    expect(
      ys.reduce(math.max) - ys.reduce(math.min),
      lessThan(8),
      reason: 'one row',
    );
  });

  group('R13 at text size 2.0 on a phone 320 dp wide', () {
    testWidgets('"Planen" keeps its whole word beside its icon, every '
        'button can be tapped', (tester) async {
      final app = await _household(tester);
      await showPage(tester, app, width: 320, textScale: 2);

      expect(txt('Planen', within: _plan), findsOneWidget);
      expectShownInFull(tester, paragraphOf('Planen', within: _plan));
      expect(
        find.descendant(of: _plan, matching: find.byType(Icon)),
        findsOneWidget,
        reason: 'the icon stays beside the word',
      );
      for (final part in [_back, _heart, _plan, _menu]) {
        expect(part.hitTestable(), findsOneWidget, reason: '$part');
        expect(
          tester.getRect(part).right,
          lessThanOrEqualTo(320),
          reason: 'inside the screen: $part',
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('the three at the right move together into a second row, '
        'flush right, in the order heart, "Planen", "⋯"; "Zurück" stays '
        'alone in the first row', (tester) async {
      final app = await _household(tester);
      await showPage(tester, app, width: 320, textScale: 2);

      final back = tester.getRect(_back);
      final heart = tester.getRect(_heart);
      final plan = tester.getRect(_plan);
      final menu = tester.getRect(_menu);
      final photo = tester.getRect(_hero);
      expect(heart.top, greaterThanOrEqualTo(back.bottom - 1));
      expect((heart.center.dy - plan.center.dy).abs(), lessThan(8));
      expect((plan.center.dy - menu.center.dy).abs(), lessThan(8));
      expect(heart.right, lessThanOrEqualTo(plan.left + 1));
      expect(plan.right, lessThanOrEqualTo(menu.left + 1));
      expect(photo.right - menu.right, lessThan(24), reason: 'flush right');
      expect(photo.contains(heart.center), isTrue, reason: 'inside the photo');
    });

    testWidgets('the name shows in full, the source stays beside it, and no '
        'button, name or source overlaps another', (tester) async {
      final app = await _household(tester);
      await showPage(tester, app, width: 320, textScale: 2);

      final name = paragraphWhere(
        (words) => words.replaceAll('-\n', '').replaceAll('\n', ' ') == _name,
        description: 'the name of the recipe',
      );
      expect(name, findsOneWidget);
      expectShownInFull(tester, name);
      final source = txt('chefkoch.de');
      expect(source, findsOneWidget);
      final rects = [
        tester.getRect(_back),
        tester.getRect(_heart),
        tester.getRect(_plan),
        tester.getRect(_menu),
        tester.getRect(name),
        tester.getRect(source),
      ];
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          expect(
            rects[i].overlaps(rects[j]),
            isFalse,
            reason: '${rects[i]} overlaps ${rects[j]}',
          );
        }
      }
      final photo = tester.getRect(_hero);
      expect(photo.contains(tester.getBottomLeft(name)), isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
