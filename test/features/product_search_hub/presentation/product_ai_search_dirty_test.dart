import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'food_estimate_photo_input.dart';

import '../../../helpers/rueckfrage_choice_question_utils.dart';
import '../acceptance/rueckfrage_harness_ki.dart';

// The dirty rule of the KI search page: it asks before leaving only when the
// input differs from what the page opened with.

final Finder _removePhoto = find.descendant(
  of: find.byType(FoodEstimatePhotoInput),
  matching: find.byIcon(Icons.close_rounded),
);

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('spaces around the text are not a change', (tester) async {
    final app = await pumpKiSearch(tester, initialPrompt: 'Nudeln');
    await typeDescription(tester, '  Nudeln ');

    await _back(tester);

    expect(questionIsOpen(), isFalse);
    expect(app.closed, isTrue);
  });

  testWidgets('a stored photo that is removed is a change', (tester) async {
    final app = await pumpKiSearch(tester, reestimates: true);
    expect(_removePhoto, findsOneWidget);

    await tester.tap(_removePhoto);
    await tester.pumpAndSettle();
    await _back(tester);

    expect(questionIsOpen(), isTrue);
    expect(app.closed, isFalse);
  });

  testWidgets('a photo that is added and removed again is no change', (
    tester,
  ) async {
    final app = await pumpKiSearch(tester);
    await takePhoto(tester);
    expect(_removePhoto, findsOneWidget);
    await tester.tap(_removePhoto);
    await tester.pumpAndSettle();

    await _back(tester);

    expect(questionIsOpen(), isFalse);
    expect(app.closed, isTrue);
  });

  testWidgets('a photo added next to a stored one is a change', (tester) async {
    final app = await pumpKiSearch(tester, reestimates: true);
    await takePhoto(tester);

    await _back(tester);

    expect(questionIsOpen(), isTrue);
    expect(app.closed, isFalse);
  });
}
