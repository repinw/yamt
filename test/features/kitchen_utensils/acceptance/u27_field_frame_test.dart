// U27: the fields and the empty photo square show a frame, so that they are
// seen on the sheet; each button stands out from what it lies on.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'sheet_harness.dart';

const _weightError = 'Bitte gib ein Gewicht größer als 0 ein.';

/// The pixels of the whole screen.
class _Shot {
  new(this._bytes, this._width);

  final ByteData _bytes;
  final int _width;

  Color at(double x, double y) {
    final i = (y.floor() * _width + x.floor()) * 4;
    return Color.fromARGB(
      255,
      _bytes.getUint8(i),
      _bytes.getUint8(i + 1),
      _bytes.getUint8(i + 2),
    );
  }
}

Future<_Shot> _shot(WidgetTester tester) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final shot = await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & view.size);
    final data = await image.toByteData();
    final result = _Shot(data!, image.width);
    image.dispose();
    return result;
  });
  return shot!;
}

double _contrast(Color a, Color b) {
  final hi = math.max(a.computeLuminance(), b.computeLuminance());
  final lo = math.min(a.computeLuminance(), b.computeLuminance());
  return (hi + 0.05) / (lo + 0.05);
}

Matcher _isColor(Color expected) => predicate<Color>(
  (color) =>
      (color.r - expected.r).abs() < 0.02 &&
      (color.g - expected.g).abs() < 0.02 &&
      (color.b - expected.b).abs() < 0.02,
  'the colour $expected',
);

/// The filled box of [field], without the error text under it.
Rect _box(WidgetTester tester, Finder field) {
  final box = InputDecorator.containerOf(
    tester.element(
      find.descendant(of: field, matching: find.byType(EditableText)),
    ),
  )!;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// The pixel [inset] pixels inside each of the four sides of [rect].
Map<String, Color> _sides(_Shot shot, Rect rect, int inset) {
  // Off the middle, clear of the pot, the labels and the corners.
  final x = rect.left + rect.width * 0.8;
  final y = rect.center.dy;
  return {
    'left': shot.at(rect.left + inset + 0.5, y),
    'right': shot.at(rect.right - inset - 0.5, y),
    'top': shot.at(x, rect.top + inset + 0.5),
    'bottom': shot.at(x, rect.bottom - inset - 0.5),
  };
}

/// A frame of [width] pixels of [frame] all around [rect], then [fill].
void _expectFrame(
  _Shot shot,
  Rect rect, {
  required int width,
  required Color frame,
  required Color fill,
  required String of,
}) {
  for (var inset = 0; inset <= width; inset++) {
    for (final MapEntry(:key, :value) in _sides(shot, rect, inset).entries) {
      expect(
        value,
        _isColor(inset < width ? frame : fill),
        reason: '$of, $key side, pixel $inset: a $width px frame',
      );
    }
  }
}

/// The label of [field]: its colour, its size as seen and where it stands.
({Color color, double size, Rect rect}) _label(
  WidgetTester tester,
  Finder field,
  String text,
) {
  final label = find.descendant(
    of: find.descendant(of: field, matching: find.text(text)),
    matching: find.byType(RichText),
  );
  final style = tester.widget<RichText>(label).text.style!;
  final rect = tester.getRect(label);
  final scale = rect.height / tester.getSize(label).height;
  return (color: style.color!, size: style.fontSize! * scale, rect: rect);
}

void main() {
  setUpAll(loadRealFonts);

  for (final (design, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    final colors = theme.extension<FoodLabelColors>()!;
    final isDark = design == 'dark';
    // Theme F1 to F3: the fill, the focus line and the label at rest.
    final fill = isDark ? colors.tile : colors.track;
    final focusLine = isDark ? colors.accent : colors.accentText;
    final labelAtRest = isDark ? colors.muted : colors.ink;
    final errorColor = theme.colorScheme.error;

    Future<void> open(WidgetTester tester) async {
      final setup = await createSetup(tester);
      await tester.pumpWidget(buildApp(setup, theme: theme).widget);
      await settle(tester);
      await openAddSheet(tester);
    }

    testWidgets('U27, $design: at rest each field and the empty square have '
        'a 1 px frame in the line colour', (tester) async {
      await open(tester);
      final shot = await _shot(tester);

      for (final (name, field) in [
        ('Name', nameField()),
        ('Gewicht, leer', weightField()),
      ]) {
        final box = _box(tester, field);
        expect(box.height, closeTo(60, 0.01), reason: '"$name" is 60 high');
        _expectFrame(
          shot,
          box,
          width: 1,
          frame: colors.rule,
          fill: fill,
          of: '"$name"',
        );
        // A corner radius of 12: outside at 2|2, inside at 4|4.
        expect(
          shot.at(box.left + 2.5, box.top + 2.5),
          isNot(_isColor(fill)),
          reason: '"$name" has round corners',
        );
        expect(
          shot.at(box.left + 4.5, box.top + 4.5),
          _isColor(fill),
          reason: '"$name" is not rounder than 12',
        );
        final label = _label(tester, field, name);
        expect(label.size, closeTo(12, 0.1), reason: 'the label in 12');
        expect(label.color, _isColor(labelAtRest), reason: 'the label colour');
        expect(label.rect.top, greaterThan(box.top), reason: 'label inside');
        expect(label.rect.bottom, lessThan(box.center.dy), reason: 'at top');
        final value = tester
            .widget<EditableText>(
              find.descendant(of: field, matching: find.byType(EditableText)),
            )
            .style;
        expect(value.fontSize, 16);
        expect(value.fontWeight, FontWeight.w500);
      }

      _expectFrame(
        shot,
        tester.getRect(photoSquare()),
        width: 1,
        frame: colors.rule,
        fill: colors.tile,
        of: 'the empty square',
      );
    });

    testWidgets('U27, $design: the focused field has a 2 px frame and its '
        'label keeps its rest colour, at the same size', (tester) async {
      await open(tester);
      final before = _box(tester, nameField());

      await tester.tap(nameField());
      await settle(tester, seconds: 1);

      expect(_box(tester, nameField()), before);
      for (final field in [nameField(), weightField()]) {
        expect(
          tester
              .widget<EditableText>(
                find.descendant(of: field, matching: find.byType(EditableText)),
              )
              .cursorColor,
          _isColor(colors.accentText),
          reason: 'the cursor shows on the field',
        );
      }
      _expectFrame(
        await _shot(tester),
        before,
        width: 2,
        frame: focusLine,
        fill: fill,
        of: 'the focused "Name"',
      );
      expect(
        _label(tester, nameField(), 'Name').color,
        _isColor(labelAtRest),
        reason: 'the label keeps its rest colour',
      );
    });

    testWidgets('U27, $design: a field with an error has a 1 px frame, 2 px '
        'with focus, in the error colour, at the same size', (tester) async {
      await open(tester);
      final before = _box(tester, weightField()).size;

      await tester.tap(greenButton('Hinzufügen'));
      await settle(tester, seconds: 1);

      for (final state in ['at rest', 'focused']) {
        if (state == 'focused') {
          await tester.tap(weightField());
          await settle(tester, seconds: 1);
        }
        final box = _box(tester, weightField());
        expect(box.size, before, reason: '$state: the same size');
        _expectFrame(
          await _shot(tester),
          box,
          width: state == 'focused' ? 2 : 1,
          frame: errorColor,
          fill: fill,
          of: 'the wrong weight, $state',
        );
        expect(
          _label(tester, weightField(), 'Gewicht, leer').color,
          _isColor(labelAtRest),
          reason: 'the label keeps its rest colour with an error',
        );
        final error = find.descendant(
          of: find.text(_weightError),
          matching: find.byType(RichText),
        );
        final style = tester.widget<RichText>(error).text.style!;
        expect(style.fontSize, 12);
        expect(style.fontWeight, FontWeight.w600);
        expect(style.color, _isColor(errorColor));
        expect(tester.getRect(error).top, greaterThanOrEqualTo(box.bottom));
      }
    });
  }

  testWidgets('U27: the square that shows the pot for a photo that does not '
      'show has the frame too', (tester) async {
    final theme = AppTheme.light();
    final colors = theme.extension<FoodLabelColors>()!;
    final setup = await createSetup(tester);
    final path = setup.seedPhoto(redJpeg());
    await tester.runAsync(() => setup.seedUtensil(imagePath: path));
    setup.storage.offline = true;
    await tester.pumpWidget(buildApp(setup, theme: theme).widget);
    await settle(tester);
    await openEditSheet(tester);

    _expectFrame(
      await _shot(tester),
      tester.getRect(photoSquare()),
      width: 1,
      frame: colors.rule,
      fill: colors.tile,
      of: 'the square of a photo that does not show',
    );
  });

  testWidgets('U27: in light the frames are seen on the sheet, and each '
      'button stands out from what it lies on', (tester) async {
    final theme = AppTheme.light();
    final tile = theme.extension<FoodLabelColors>()!.tile;
    final setup = await createSetup(tester);
    await tester.pumpWidget(buildApp(setup, theme: theme).widget);
    await settle(tester);
    // The button's fill and how it contrasts with what lies around it.
    ({Color fill, double contrast}) buttonLook(_Shot shot, Finder button) {
      final rect = tester.getRect(button);
      final fill = shot.at(rect.left + 6, rect.center.dy);
      final ground = shot.at(rect.left - 3, rect.center.dy);
      return (fill: fill, contrast: _contrast(fill, ground));
    }

    final add = buttonLook(await _shot(tester), buttonOf('Hinzufügen'));
    expect(add.fill, _isColor(tile), reason: '"Hinzufügen" on the page');
    expect(add.contrast, greaterThanOrEqualTo(1.15), reason: 'on the page');

    await openAddSheet(tester);
    final shot = await _shot(tester);
    for (final (name, rect) in [
      ('"Name"', _box(tester, nameField())),
      ('"Gewicht, leer"', _box(tester, weightField())),
      ('the empty square', tester.getRect(photoSquare())),
    ]) {
      final sheet = shot.at(rect.left - 3, rect.center.dy);
      for (final MapEntry(:key, :value) in _sides(shot, rect, 0).entries) {
        expect(
          _contrast(value, sheet),
          greaterThanOrEqualTo(1.5),
          reason: '$name, $key side, against the sheet',
        );
      }
    }
    for (final label in ['Foto machen', 'Galerie']) {
      final look = buttonLook(shot, buttonOf(label));
      expect(look.fill, isNot(_isColor(tile)), reason: '"$label"');
      expect(look.contrast, greaterThanOrEqualTo(1.15), reason: '"$label"');
    }
  });
}
