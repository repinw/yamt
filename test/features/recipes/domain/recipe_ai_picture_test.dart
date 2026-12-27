import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/recipe_ai_picture.dart';

void main() {
  // Local times: a try counts by the calendar day of the phone.
  RecipeAiPicture tried({required DateTime at, int tries = 1, String? url}) =>
      RecipeAiPicture(tries: tries, startedAt: at.toUtc(), url: url);

  group('mayTry', () {
    final evening = DateTime(2026, 12, 20, 18);

    test('is false on the same day, even long after the last try', () {
      expect(
        tried(at: DateTime(2026, 12, 20, 0, 5))
            .mayTry(DateTime(2026, 12, 20, 23, 59)),
        isFalse,
      );
    });

    test('is false on the next day before ten minutes passed', () {
      final late = DateTime(2026, 12, 20, 23, 55);
      expect(tried(at: late).mayTry(DateTime(2026, 12, 21, 0, 4)), isFalse);
    });

    test('is true across midnight once ten minutes passed', () {
      final late = DateTime(2026, 12, 20, 23, 55);
      expect(tried(at: late).mayTry(DateTime(2026, 12, 21, 0, 5)), isTrue);
      expect(tried(at: late).mayTry(DateTime(2026, 12, 21, 0, 30)), isTrue);
    });

    test('is true on a later day', () {
      expect(tried(at: evening).mayTry(DateTime(2026, 12, 22, 9)), isTrue);
    });

    test('allows a third try but not a fourth', () {
      final later = DateTime(2026, 12, 25, 9);
      expect(tried(at: evening).mayTry(later), isTrue);
      expect(tried(tries: 2, at: evening).mayTry(later), isTrue);
      expect(tried(tries: 3, at: evening).mayTry(later), isFalse);
    });

    test('is false once the picture is made', () {
      expect(
        tried(
          at: evening,
          url: 'https://example.test/a.jpg',
        ).mayTry(DateTime(2026, 12, 25, 9)),
        isFalse,
      );
    });
  });

  test('the record keeps tries, start and url through its stored form', () {
    final picture = tried(tries: 2, at: DateTime(2026, 12, 20, 18), url: 'u');

    final read = RecipeAiPicture.fromJson(picture.toJson());

    expect(read.tries, 2);
    expect(read.startedAt, picture.startedAt);
    expect(read.url, 'u');
  });

  test('an unknown key in the stored form is an error', () {
    expect(
      () => RecipeAiPicture.fromJson(const {
        'tries': 1,
        'started_at': '2026-12-20T10:00:00.000Z',
        'extra': 1,
      }),
      throwsA(anything),
    );
  });
}
