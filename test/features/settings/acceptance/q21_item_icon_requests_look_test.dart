import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'item_icon_requests_harness.dart';

// Source: Q21 (Look) in lib/features/settings/CRITERIA.md (#967,
// 2026-12-28; user 2026-12-17, "ganz zeigen"). The decision is tested, not
// the pixels: title and second line show in full (no cut-off with „…“), the
// switch stays whole beside them, nothing overflows, the row is at least
// 48 x 48 to tap, and a screen reader gets the title, the second line and the
// state of the switch.

bool _announcesSwitch(SemanticsNode node, {required bool on}) {
  var found = false;
  void visit(SemanticsNode current) {
    final flags = current.getSemanticsData().flagsCollection;
    if (flags.isToggled == (on ? Tristate.isTrue : Tristate.isFalse)) {
      found = true;
    }
    current.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(node);
  return found;
}

void main() {
  for (final locale in ['de', 'en']) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('Q21: $locale, ${brightness.name}, text size $scale: the '
            'row shows in full', (tester) async {
          final semantics = tester.ensureSemantics();
          await pumpSettingsWithIconRequests(
            tester,
            choice: FakeItemIconRequests(initial: true),
            locale: locale,
            brightness: brightness,
            textScale: scale,
          );
          await showIconRequestsRow(tester);
          final title = locale == 'de'
              ? iconRequestsTitleDe
              : iconRequestsTitleEn;
          final subtitle = locale == 'de'
              ? iconRequestsSubtitleDe
              : iconRequestsSubtitleEn;

          for (final words in [title, subtitle]) {
            final finder = find.descendant(
              of: iconRequestsRow,
              matching: find.text(words),
            );
            expect(finder, findsOneWidget);
            final text = tester.widget<Text>(finder);
            expect(
              text.overflow,
              isNot(TextOverflow.ellipsis),
              reason: '"$words" is not cut off',
            );
            expect(
              tester.renderObject<RenderParagraph>(finder).didExceedMaxLines,
              isFalse,
              reason: '"$words" shows in full',
            );
          }
          final screen =
              tester.view.physicalSize / tester.view.devicePixelRatio;
          final switchRect = tester.getRect(iconRequestsSwitch);
          expect(switchRect.left, greaterThanOrEqualTo(0));
          expect(switchRect.right, lessThanOrEqualTo(screen.width));
          final row = tester.getRect(iconRequestsRow);
          expect(row.height, greaterThanOrEqualTo(48));
          expect(row.width, greaterThanOrEqualTo(48));
          expect(tester.takeException(), isNull, reason: 'nothing overflows');

          final node = tester.getSemantics(iconRequestsRow);
          final spoken = [
            node.label,
            ...[
              for (final text in tester.widgetList<Text>(
                find.descendant(
                  of: iconRequestsRow,
                  matching: find.byType(Text),
                ),
              ))
                text.data ?? '',
            ],
          ].join(' ');
          expect(spoken, contains(title));
          expect(spoken, contains(subtitle));
          expect(_announcesSwitch(node, on: true), isTrue);
          semantics.dispose();
        });
      }
    }
  }

  testWidgets('Q21: a screen reader announces the switch as off when it is '
      'off', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSettingsWithIconRequests(
      tester,
      choice: FakeItemIconRequests(initial: false),
    );
    await showIconRequestsRow(tester);

    expect(
      _announcesSwitch(tester.getSemantics(iconRequestsRow), on: false),
      isTrue,
    );
    semantics.dispose();
  });
}
