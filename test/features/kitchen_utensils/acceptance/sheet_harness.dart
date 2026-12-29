// Shared checks of the sheets "Utensil hinzufügen" and "Utensil bearbeiten"
// (U17, U18, U23, U26): the photo beside the fields, two grey buttons, the
// green button.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance_harness.dart';

/// The square for the photo in the open sheet.
Finder photoSquare() => find.byKey(photoSquareKey);

/// The field "Name" of the open sheet.
Finder nameField() => find.widgetWithText(TextField, 'Name');

/// The field "Gewicht, leer" of the open sheet.
Finder weightField() => find.widgetWithText(TextField, 'Gewicht, leer');

/// The grey button with the text [label] (a button, not the text).
Finder buttonOf(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
);

/// The green button with the text [label]; the last one, because the page
/// under the sheet may have a button of the same name.
Finder greenButton(String label) =>
    find.widgetWithText(FilledButton, label).last;

/// The title of the open sheet.
Finder sheetTitle(String title) => find.text(title);

/// The rectangle of the visible part of the screen, above a keyboard of
/// [keyboard] dp.
Rect visibleArea(WidgetTester tester, {double keyboard = 0}) {
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  return Rect.fromLTWH(0, 0, size.width, size.height - keyboard);
}

/// Opens a keyboard of [height] dp on the test screen, like the phone's.
void openKeyboard(WidgetTester tester, [double height = 300]) {
  tester.view.viewInsets = FakeViewPadding(bottom: height);
  addTearDown(tester.view.resetViewInsets);
}

/// Whether the icon [icons] shows in the button [button].
bool buttonHasIcon(Finder button, List<IconData> icons) => find
    .descendant(
      of: button,
      matching: find.byWidgetPredicate(
        (widget) => widget is Icon && icons.contains(widget.icon),
      ),
    )
    .evaluate()
    .isNotEmpty;

final List<IconData> _cameraIcons = [
  Icons.photo_camera,
  Icons.photo_camera_rounded,
  Icons.photo_camera_outlined,
  Icons.camera_alt,
  Icons.camera_alt_rounded,
  Icons.camera_alt_outlined,
];

final List<IconData> _pictureIcons = [
  Icons.photo_library,
  Icons.photo_library_rounded,
  Icons.photo_library_outlined,
  Icons.image,
  Icons.image_rounded,
  Icons.image_outlined,
  Icons.photo,
  Icons.photo_rounded,
  Icons.photo_outlined,
  Icons.collections,
  Icons.collections_rounded,
  Icons.collections_outlined,
];

/// Checks the layout of U17 and U18 of the open sheet: the square on the
/// left under the title (with the close button right of the title), the
/// fields on its right one above the other with "g" at the end of the
/// weight, two grey buttons of equal width side by side under all of them,
/// the green button [save] under those, and [below] under the green button.
void expectSheetLayout(
  WidgetTester tester, {
  required String title,
  required String save,
  String? below,
}) {
  final titleRect = tester.getRect(sheetTitle(title));
  final close = find.byKey(AppSheet.closeKey);
  expect(close, findsOneWidget, reason: 'the close button (X) of the sheet');
  expect(
    tester.getCenter(close).dx,
    greaterThan(titleRect.right - 1),
    reason: 'the X stands right of the title',
  );
  expect(
    tester.getCenter(close).dy,
    closeTo(titleRect.center.dy, titleRect.height),
    reason: 'the X stands on the line of the title',
  );

  final square = tester.getRect(photoSquare());
  final name = tester.getRect(nameField());
  final weight = tester.getRect(weightField());
  final camera = buttonOf('Foto machen');
  final gallery = buttonOf('Galerie');
  expect(camera, findsOneWidget, reason: 'the grey button "Foto machen"');
  expect(gallery, findsOneWidget, reason: 'the grey button "Galerie"');
  final cameraRect = tester.getRect(camera);
  final galleryRect = tester.getRect(gallery);
  final saveRect = tester.getRect(greenButton(save));

  expect(square.width, closeTo(134, 0.5), reason: '134 dp wide');
  expect(square.height, closeTo(134, 0.5), reason: '134 dp high');
  expect(square.top, greaterThan(titleRect.bottom - 1), reason: 'under title');
  expect(name.left, greaterThan(square.right - 1), reason: 'name on the right');
  expect(weight.left, greaterThan(square.right - 1));
  expect(name.left, closeTo(weight.left, 1), reason: 'the fields line up');
  expect(
    weight.top,
    greaterThan(name.bottom - 1),
    reason: 'the weight under the name',
  );
  expect(
    find.descendant(of: weightField(), matching: find.text('g')),
    findsOneWidget,
    reason: 'the weight field has "g"',
  );
  // Theme F11 (U18, changed 2026-12-27): the "g" stands directly behind the
  // number, not at the end of the field.
  final unitRect = tester.getRect(
    find.descendant(of: weightField(), matching: find.text('g')),
  );
  final numberRect = tester.getRect(
    find.descendant(of: weightField(), matching: find.byType(EditableText)),
  );
  expect(
    unitRect.left - numberRect.right,
    inInclusiveRange(-4, 16),
    reason:
        '"g" stands directly behind the number (at most one space, 16 wide '
        'without app fonts)',
  );
  expect(
    weight.right - unitRect.right,
    greaterThan(weight.width / 2),
    reason: '"g" is not at the end of the field',
  );

  final fieldsBottom = [
    square.bottom,
    weight.bottom,
  ].reduce((a, b) => a > b ? a : b);
  expect(cameraRect.top, greaterThan(fieldsBottom - 1), reason: 'under both');
  expect(galleryRect.top, closeTo(cameraRect.top, 1), reason: 'side by side');
  expect(
    cameraRect.left,
    lessThan(galleryRect.left),
    reason: '"Foto machen" left of "Galerie"',
  );
  expect(
    cameraRect.width,
    closeTo(galleryRect.width, 1),
    reason: 'two buttons of equal width',
  );
  expect(buttonHasIcon(camera, _cameraIcons), isTrue, reason: 'camera icon');
  expect(buttonHasIcon(gallery, _pictureIcons), isTrue, reason: 'picture icon');
  expect(
    saveRect.top,
    greaterThan(cameraRect.bottom - 1),
    reason: 'the green button under the grey ones',
  );
  if (below != null) {
    expect(
      tester.getRect(find.text(below)).top,
      greaterThan(saveRect.bottom - 1),
      reason: '"$below" under the green button',
    );
  }

  for (final retired in [
    'Anderes Foto',
    'Aus der Galerie',
    'Leer, in g',
    'Foto',
    'Foto hinzufügen',
  ]) {
    expect(find.text(retired), findsNothing, reason: 'no "$retired"');
  }
  expect(
    find.textContaining('damit du das Utensil später erkennst'),
    findsNothing,
    reason: 'no hint over several lines',
  );
}

/// The photo shown in the square: a network image or the bytes just picked.
Finder shownPhoto() => find.descendant(
  of: photoSquare(),
  matching: find.byWidgetPredicate((widget) {
    if (widget is AppCachedNetworkImage) return true;
    if (widget is! Image) return false;
    final provider = widget.image;
    return provider is MemoryImage ||
        (provider is ResizeImage && provider.imageProvider is MemoryImage);
  }),
);

/// The bytes of the photo just picked, shown in the square.
List<int>? shownBytes(WidgetTester tester) {
  for (final element in shownPhoto().evaluate()) {
    final widget = element.widget;
    if (widget is! Image) continue;
    final provider = widget.image;
    if (provider is MemoryImage) return provider.bytes;
    if (provider is ResizeImage && provider.imageProvider is MemoryImage) {
      return (provider.imageProvider as MemoryImage).bytes;
    }
  }
  return null;
}
