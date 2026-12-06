import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_card.dart';

import 'acceptance_harness.dart';

const _childKey = ValueKey<String>('card-child');

Iterable<Element> _inside(WidgetTester tester) => find
    .descendant(
      of: find.byType(AppCard),
      matching: find.byWidgetPredicate((_) => true),
    )
    .evaluate();

void main() {
  Future<void> pump(WidgetTester tester) => pumpGerman(
    tester,
    const AppCard(child: SizedBox(key: _childKey, width: 100, height: 40)),
  );

  testWidgets('B1: the card has corner radius 16', (tester) async {
    await pump(tester);
    final radii = <double>{};
    for (final element in _inside(tester)) {
      final w = element.widget;
      ShapeBorder? shape;
      Decoration? decoration;
      if (w is Card) shape = w.shape;
      if (w is Material) shape = w.shape;
      if (w is DecoratedBox) decoration = w.decoration;
      if (shape is RoundedRectangleBorder) {
        final r = shape.borderRadius;
        if (r is BorderRadius) radii.add(r.topLeft.x);
      }
      if (decoration is BoxDecoration) {
        final r = decoration.borderRadius;
        if (r is BorderRadius) radii.add(r.topLeft.x);
      }
    }
    expect(radii, contains(16.0));
  });

  testWidgets('B1: one-line hairline border, no 2 px border', (tester) async {
    await pump(tester);
    final widths = <double>[];
    for (final element in _inside(tester)) {
      final w = element.widget;
      if (w is Card && w.shape is RoundedRectangleBorder) {
        widths.add((w.shape! as RoundedRectangleBorder).side.width);
      }
      if (w is Material && w.shape is RoundedRectangleBorder) {
        widths.add((w.shape! as RoundedRectangleBorder).side.width);
      }
      if (w is DecoratedBox && w.decoration is BoxDecoration) {
        final border = (w.decoration as BoxDecoration).border;
        if (border is Border) widths.add(border.top.width);
      }
    }
    final drawn = widths.where((x) => x > 0);
    expect(drawn, isNotEmpty, reason: 'a border is drawn');
    expect(drawn.every((x) => x <= 1), isTrue, reason: 'hairline: $drawn');
  });

  testWidgets('B1: elevation 0 and no shadow', (tester) async {
    await pump(tester);
    for (final element in _inside(tester)) {
      final w = element.widget;
      if (w is Card) expect(w.elevation ?? 0, 0);
      if (w is Material) expect(w.elevation, 0);
      if (w is PhysicalModel) fail('PhysicalModel draws a shadow');
      if (w is DecoratedBox && w.decoration is BoxDecoration) {
        final shadow = (w.decoration as BoxDecoration).boxShadow;
        expect(shadow == null || shadow.isEmpty, isTrue);
      }
    }
  });

  testWidgets('B1: inner padding 16 on every side', (tester) async {
    await pump(tester);
    final card = tester.getSize(find.byType(AppCard));
    expect(card, const Size(132, 72));
    expect(
      tester.getTopLeft(find.byKey(_childKey)) -
          tester.getTopLeft(find.byType(AppCard)),
      const Offset(16, 16),
    );
  });
}
