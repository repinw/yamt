import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_picture_prompt.dart';

void main() {
  test('every line and every step is in the request', () {
    final prompt = recipePicturePrompt(
      lines: ['200 g Linsen', '1 Zwiebel'],
      steps: ['Linsen kochen', 'Zwiebel würfeln'],
    );

    for (final text in [
      '200 g Linsen',
      '1 Zwiebel',
      'Linsen kochen',
      'Zwiebel würfeln',
    ]) {
      expect(prompt, contains(text));
    }
  });

  test('the request has no name to take: a person in a name cannot leak', () {
    // The function takes only lines and steps, so nothing else is in it.
    final prompt = recipePicturePrompt(lines: ['1 Ei'], steps: const []);

    expect(prompt, contains('1 Ei'));
    expect(prompt, isNot(contains('Steps')));
  });

  test('it asks for a photo of the dish without text or people', () {
    final prompt = recipePicturePrompt(lines: ['1 Ei'], steps: ['Braten']);

    expect(prompt, contains('Photorealistic'));
    expect(prompt, contains('No text'));
    expect(prompt, contains('people'));
  });

  test('the lines come in their order, before the steps', () {
    final prompt = recipePicturePrompt(
      lines: ['b-Zeile', 'a-Zeile'],
      steps: ['Schritt'],
    );

    expect(prompt.indexOf('b-Zeile'), lessThan(prompt.indexOf('a-Zeile')));
    expect(prompt.indexOf('a-Zeile'), lessThan(prompt.indexOf('Schritt')));
  });
}
