import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_bottom_frame.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';

import 'acceptance_harness.dart';

/// The tall-and-narrow phone of the "Inhalt über der Leiste" tests: short
/// enough that every tab scrolls.
const phoneSize = Size(420, 640);

/// The system font sizes and the system navigations of K17 and K18.
const textScales = [1.0, 1.3, 2.0];
const bottomInsets = [0.0, 24.0, 48.0];

/// The capsule: the outermost box around the tab words of the bar, inside its
/// frame.
Rect capsuleRect(WidgetTester tester) {
  final word = find.descendant(
    of: find.byType(HomeBottomNavBar),
    matching: find.text('Vorrat'),
  );
  final boxes = find.ancestor(
    of: word,
    matching: find.descendant(
      of: find.descendant(
        of: find.byType(AppBottomFrame),
        matching: find.byType(SafeArea),
      ),
      matching: find.byType(DecoratedBox),
    ),
  );
  Rect? outer;
  for (final box in boxes.evaluate()) {
    final rect = tester.getRect(find.byElementPredicate((e) => e == box));
    if (outer == null || rect.top < outer.top) {
      outer = rect;
    }
  }
  return outer!;
}

/// The lime button.
Rect buttonRect(WidgetTester tester) =>
    tester.getRect(find.byKey(HomeBottomNavBar.actionKey));

/// The top edge of the bar: the higher of the capsule and the lime button.
double barTop(WidgetTester tester) {
  final capsule = capsuleRect(tester).top;
  final button = buttonRect(tester).top;
  return capsule < button ? capsule : button;
}

/// The menu's frame: its box ends at its top edge (K24).
Rect frameRect(WidgetTester tester) =>
    tester.getRect(find.byType(AppBottomFrame));

/// Expects the last element of the page above the top of the bar's frame, so
/// neither the frame nor the page's edge cuts it.
void expectLastAboveFrame(WidgetTester tester, {String? reason}) {
  final top = frameRect(tester).top;
  final bottom = lastTextBottom(tester);
  expect(
    bottom,
    lessThanOrEqualTo(top),
    reason: '${reason ?? ''} last text bottom $bottom, frame top $top',
  );
}

/// Scrolls the page of the tab to its very end by dragging it, as a finger
/// does, until the vertical scrollable with the most to scroll cannot move.
Future<void> scrollToEnd(WidgetTester tester) async {
  // Generous cap: names are shown in full and wrap, so a page at a large
  // font can be many thousand pixels tall.
  for (var i = 0; i < 400; i += 1) {
    ScrollPosition? longest;
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      final position = state.position;
      if (position.axis == Axis.vertical &&
          (longest == null ||
              position.maxScrollExtent > longest.maxScrollExtent)) {
        longest = position;
      }
    }
    if (longest!.pixels >= longest.maxScrollExtent) {
      return;
    }
    await scrollBy(tester, 300);
  }
  fail('the end of the page was not reached after 400 drags of 300 px');
}

/// Scrolls the page under the finger by [delta] pixels, towards the end.
Future<void> scrollBy(WidgetTester tester, double delta) async {
  await tester.dragFrom(const Offset(210, 320), Offset(0, -delta));
  await settle(tester);
}

/// The lowest bottom edge of any text, icon or box that starts on the
/// screen and is not
/// part of the bar: the bottom of the last element.
double lastTextBottom(WidgetTester tester) {
  final height = tester.view.physicalSize.height;
  final bar = find.byType(HomeBottomNavBar);
  var bottom = 0.0;
  final elements = find
      .byWidgetPredicate(
        (widget) =>
            widget is Text ||
            widget is Icon ||
            widget is DecoratedBox ||
            widget is Card ||
            widget is ListTile,
      )
      .evaluate();
  for (final text in elements) {
    final finder = find.byElementPredicate((e) => e == text);
    if (find.descendant(of: bar, matching: finder).evaluate().isNotEmpty) {
      continue;
    }
    final rect = tester.getRect(finder);
    // Boxes taller than 300 px are page-wide backgrounds; a text or an icon
    // is always an element of the page, however tall its wrapped name is.
    final isContent = text.widget is Text || text.widget is Icon;
    if (rect.top >= height ||
        rect.height == 0 ||
        (!isContent && rect.height > 300)) {
      continue;
    }
    if (rect.bottom > bottom) {
      bottom = rect.bottom;
    }
  }
  return bottom;
}

/// Expects the last element of the page above the bar with a visible gap.
void expectLastAboveBar(WidgetTester tester, {String? reason}) {
  final top = barTop(tester);
  final bottom = lastTextBottom(tester);
  expect(
    bottom,
    lessThan(top),
    reason: '${reason ?? ''} last text bottom $bottom, bar top $top',
  );
}

/// Pixels of the whole screen with everything over the page, such as a snack
/// bar, as RGBA bytes.
Future<ByteData> screenPixelsWithOverlays(WidgetTester tester) async {
  final view = tester.binding.renderViews.single;
  final data = await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(
      Offset.zero & tester.view.physicalSize,
    );
    final bytes = await image.toByteData();
    image.dispose();
    return bytes;
  });
  return data!;
}

/// Expects that the snack bar and the bar below it are one surface: no gap,
/// and one colour above and below the top edge of [bar], also at the corners.
Future<void> expectOneSurface(WidgetTester tester, Finder bar) async {
  final edge = tester.getRect(bar).top;
  final card = tester.getRect(find.byType(AppSnackBarCard));
  expect(card.bottom, greaterThanOrEqualTo(edge), reason: 'no gap');
  final pixels = await screenPixelsWithOverlays(tester);
  final ratio = tester.view.devicePixelRatio;
  final width = tester.view.physicalSize.width.toInt();
  int at(double x, double y) =>
      pixels.getUint32(((y * ratio).round() * width + (x * ratio).round()) * 4);
  for (final x in [card.left + 3, card.right - 3]) {
    final ground = at(x, edge + 5);
    for (var y = edge - 5; y <= edge + 5; y += 1) {
      for (final shift in [8, 16, 24]) {
        expect(
          at(x, y) >> shift & 0xFF,
          // An edge between two pixels rounds by one step, which nobody sees.
          closeTo(ground >> shift & 0xFF, 1),
          reason: 'the seam at $x, $y',
        );
      }
    }
  }
}

/// Pixels of the page as RGBA bytes.
Future<ByteData> screenPixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes;
  });
  return data!;
}
