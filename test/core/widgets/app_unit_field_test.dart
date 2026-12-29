// Tests of the shared unit helper, core theme CRITERIA F11 ("The unit stands
// directly behind the number").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_unit_field.dart';

const _style = TextStyle(fontSize: 20);

double _textWidth(String text) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: _style),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

Future<TextEditingController> _pump(
  WidgetTester tester, {
  String text = '',
  String? hint,
  double width = 300,
  String unit = 'g',
  bool centered = false,
  bool isHintPhrase = false,
  double scale = 1,
}) async {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: Builder(
              builder: (context) => TextField(
                key: const Key('unit_field'),
                controller: controller,
                style: _style,
                decoration: appUnitFieldDecoration(
                  controller: controller,
                  unit: unit,
                  style: _style,
                  hintText: hint,
                  centered: centered,
                  isHintPhrase: isHintPhrase,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return controller;
}

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder.first);

void main() {
  testWidgets('F11: the unit stands one space behind the number', (
    tester,
  ) async {
    await _pump(tester, text: '1250');

    final unit = _rect(tester, find.text('g'));
    final number = _rect(tester, find.byType(EditableText));

    expect(unit.left, closeTo(number.left + _textWidth('1250 '), 3));
    expect(unit.bottom, closeTo(number.bottom, 6));
  });

  testWidgets('F11: empty with a hint, the unit stands directly behind the '
      'hint', (tester) async {
    await _pump(tester, hint: '–');

    expect(find.textContaining('– g', findRichText: true), findsOneWidget);
  });

  testWidgets('F11: a number too long for the field keeps the unit whole', (
    tester,
  ) async {
    await _pump(tester, text: '123456789,5', width: 150);

    final field = _rect(tester, find.byKey(const Key('unit_field')));
    final unit = _rect(tester, find.text('g'));
    final number = _rect(tester, find.byType(EditableText));

    expect(tester.takeException(), isNull);
    expect(unit.width, closeTo(_textWidth('g'), 0.5));
    expect(unit.right, lessThanOrEqualTo(field.right + 0.5));
    expect(
      number.right,
      lessThanOrEqualTo(unit.left + 0.5),
      reason: 'no digit lies under the unit',
    );
  });

  testWidgets('F11: the unit does not move up or down between empty and "1"', (
    tester,
  ) async {
    final controller = await _pump(tester);

    final emptyUnit = _rect(tester, find.text('g'));
    final emptyField = _rect(tester, find.byKey(const Key('unit_field')));
    expect(find.text('g'), findsOneWidget, reason: 'shown while empty');

    controller.text = '1';
    await tester.pump();

    final filledUnit = _rect(tester, find.text('g'));
    final filledField = _rect(tester, find.byKey(const Key('unit_field')));

    expect(filledUnit.top, closeTo(emptyUnit.top, 0.5));
    expect(filledUnit.bottom, closeTo(emptyUnit.bottom, 0.5));
    expect(filledField.height, closeTo(emptyField.height, 0.5));
    expect(
      filledUnit.left,
      greaterThan(emptyUnit.left),
      reason: 'typing "1" pushes the unit right',
    );
  });

  for (final (number, unit) in [
    ('180', 'cm'),
    ('2,49', '€'),
    ('250', 'ml'),
    ('45', 'g pro Stück'),
  ]) {
    testWidgets('F11: "$number $unit" stands together at the start', (
      tester,
    ) async {
      await _pump(tester, text: number, unit: unit, width: 340);

      expect(
        _rect(tester, find.text(unit)).left,
        closeTo(
          _rect(tester, find.byType(EditableText)).left +
              _textWidth('$number '),
          3,
        ),
      );
    });
  }

  testWidgets('F11: centred, number and unit stand in the middle as one '
      'group', (tester) async {
    await _pump(tester, text: '3', unit: 'Stück', centered: true);

    final field = _rect(tester, find.byKey(const Key('unit_field')));
    final number = _rect(tester, find.byType(EditableText));
    final unit = _rect(tester, find.text('Stück'));
    expect((number.left + unit.right) / 2, closeTo(field.center.dx, 3));
    expect(unit.left, closeTo(number.left + _textWidth('3 '), 3));
  });

  testWidgets('F11: a hint that is a phrase stands alone, the unit comes with '
      'the number', (tester) async {
    final controller = await _pump(
      tester,
      hint: 'Gewicht, falls du es weißt',
      unit: 'g pro Stück',
      isHintPhrase: true,
      width: 700,
    );
    expect(find.text('Gewicht, falls du es weißt'), findsOneWidget);
    expect(
      find.textContaining('g pro Stück', findRichText: true),
      findsNothing,
    );

    controller.text = '45';
    await tester.pump();
    expect(find.text('g pro Stück'), findsOneWidget);
  });

  testWidgets('F11: empty without a hint, the unit starts where the first '
      'digit will', (tester) async {
    final controller = await _pump(tester);
    final unit = _rect(tester, find.text('g')).left;

    controller.text = '1';
    await tester.pump();

    expect(unit, closeTo(_rect(tester, find.byType(EditableText)).left, 0.5));
  });

  testWidgets('F11: "1250 g" stays on one line at text size 2.0, the field '
      'grows', (tester) async {
    await _pump(tester, text: '1250', width: 328);
    final height = _rect(tester, find.byKey(const Key('unit_field'))).height;

    await _pump(tester, text: '1250', width: 328, scale: 2);

    final field = _rect(tester, find.byKey(const Key('unit_field')));
    final unit = _rect(tester, find.text('g'));
    expect(tester.takeException(), isNull);
    expect(field.height, greaterThan(height));
    expect(
      unit.center.dy,
      closeTo(_rect(tester, find.byType(EditableText)).center.dy, 8),
    );
    expect(unit.right, lessThanOrEqualTo(field.right));
  });
}
