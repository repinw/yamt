import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'prepared_meal_edit_header.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';
import 'rueckfrage_harness.dart';

// K53: a photo that is added and removed again leaves the editor as it was; a
// stored photo that is cleared is a change.

class _OnePhotoPicker implements PreparedMealImagePicker {
  @override
  bool get supportsCamera => false;

  @override
  Future<Uint8List?> pickFromCamera() async => null;

  @override
  Future<Uint8List?> pickFromFile() async => Uint8List.fromList([
    // A 1x1 PNG.
    137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1,
    0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84,
    120, 156, 99, 248, 255, 255, 63, 0, 5, 254, 2, 254, 167, 53, 129, 132, 0,
    0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
  ]);
}

const _closeKey = Key('prepared_meal_edit_close');

Future<void> _picture(WidgetTester tester, String choice) async {
  await tester.tap(find.byKey(PreparedMealEditHeader.pictureKey));
  await settle(tester);
  await tester.tap(find.byKey(Key('prepared_meal_edit_picture_$choice')));
  await settle(tester);
}

Future<MealEditApp> _open(WidgetTester tester, {String? imageUrl}) async {
  final app = await pumpLinsensuppe(
    tester,
    imageUrl: imageUrl,
    overrides: [
      preparedMealImagePickerProvider.overrideWithValue(_OnePhotoPicker()),
    ],
  );
  await openEditor(tester);
  return app;
}

void main() {
  testWidgets('K53: a photo added and removed again closes the editor, no '
      'question', (tester) async {
    await _open(tester);
    await _picture(tester, 'file');
    await _picture(tester, 'remove');

    await tester.tap(find.byKey(_closeKey));
    await settle(tester);

    expect(questionIsOpen(), isFalse);
    expect(find.byType(PreparedMealEditPage), findsNothing);
  });

  testWidgets('K53: a stored photo that is cleared asks "Änderungen '
      'verwerfen?"', (tester) async {
    await _open(tester, imageUrl: 'https://example.com/linsensuppe.jpg');
    await _picture(tester, 'remove');

    await tester.tap(find.byKey(_closeKey));
    await settle(tester);

    expectQuestion(
      tester,
      title: 'Änderungen verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Die Mahlzeit bleibt, wie sie war.',
      safe: safeContinue,
    );
    expect(find.byType(PreparedMealEditPage), findsOneWidget);
  });
}
