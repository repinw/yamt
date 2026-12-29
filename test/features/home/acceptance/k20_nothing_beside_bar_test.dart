import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'bar_geometry.dart';

void main() {
  for (final tab in AcceptanceTab.values) {
    testWidgets('K20: ${tab.name}, content passing under the bar shows '
        'nowhere beside or below the capsule and the lime button', (
      tester,
    ) async {
      await pumpHomeShell(
        tester,
        tab: tab,
        size: phoneSize,
        vorratFoods: 30,
        recipes: 30,
        calorieEntries: diaryEntries(24),
      );
      final capsule = capsuleRect(tester).inflate(2);
      final button = buttonRect(tester).inflate(2);
      // Beside its round top corners the page shows, as beside any card.
      final frame = RRect.fromRectAndCorners(
        frameRect(tester).deflate(1),
        topLeft: const Radius.circular(24),
        topRight: const Radius.circular(24),
      );
      final top = barTop(tester).ceil();
      final width = tester.view.physicalSize.width.toInt();
      final height = tester.view.physicalSize.height.toInt();

      // Whatever the page shows between the bar's top edge and the screen
      // bottom, outside the capsule and the button, must not change when the
      // content moves: a solid background looks the same at every scroll
      // position, content that shows through does not.
      final seen = <String>[];
      var before = await screenPixels(tester);
      for (var step = 1; step <= 6; step += 1) {
        await scrollBy(tester, 170);
        final after = await screenPixels(tester);
        var changed = 0;
        Offset? first;
        for (var y = top; y < height; y += 1) {
          for (var x = 0; x < width; x += 1) {
            final point = Offset(x + .5, y + .5);
            if (capsule.contains(point) ||
                button.contains(point) ||
                !frame.contains(point)) {
              continue;
            }
            if (_differs(before, after, (y * width + x) * 4)) {
              changed += 1;
              first ??= Offset(x.toDouble(), y.toDouble());
            }
          }
        }
        if (changed > 0) {
          seen.add('scroll step $step: $changed pixels changed, first $first');
        }
        before = after;
      }

      expect(
        seen,
        isEmpty,
        reason: 'content shows between the bar top $top and the screen bottom',
      );
    });
  }
}

bool _differs(ByteData a, ByteData b, int i) {
  for (var c = 0; c < 3; c += 1) {
    if ((a.getUint8(i + c) - b.getUint8(i + c)).abs() > 2) {
      return true;
    }
  }
  return false;
}
