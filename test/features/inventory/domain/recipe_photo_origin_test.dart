import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_photo_origin.dart';

import '../../../support/prepared_meal_test_data.dart';

PreparedMeal _recipe({String? imageUrl, String? imageAssetId}) =>
    preparedMealTestData(imageAssetId: imageAssetId)
        .copyWith(imageUrl: imageUrl);

void main() {
  test('a recipe without any picture has no own photo', () {
    expect(_recipe().hasOwnPhoto, isFalse);
  });

  test('a local photo is an own photo', () {
    expect(_recipe(imageAssetId: 'asset-1').hasOwnPhoto, isTrue);
  });

  test('the AI picture as a real storage link (%2F) is not an own photo', () {
    const url =
        'https://firebasestorage.googleapis.com/v0/b/yamt.appspot.com/o/'
        'households%2Fh1%2Frecipes%2Fr1%2Fimages%2Fcover.jpg'
        '?alt=media&token=abc';

    expect(_recipe(imageUrl: url).hasOwnPhoto, isFalse);
  });

  test('the AI picture of an old users/ path is not an own photo', () {
    const url =
        'https://firebasestorage.googleapis.com/v0/b/yamt.appspot.com/o/'
        'users%2Fu1%2Frecipes%2Fr1%2Fimages%2Fcover.jpg?alt=media&token=abc';

    expect(_recipe(imageUrl: url).hasOwnPhoto, isFalse);
  });

  test('another photo in the storage of the recipe is an own photo', () {
    const url =
        'https://firebasestorage.googleapis.com/v0/b/yamt.appspot.com/o/'
        'households%2Fh1%2Frecipes%2Fr1%2Fimages%2Fphoto.jpg?alt=media';

    expect(_recipe(imageUrl: url).hasOwnPhoto, isTrue);
  });

  test('an imported photo of a web page is an own photo', () {
    expect(
      _recipe(imageUrl: 'https://example.test/import.jpg').hasOwnPhoto,
      isTrue,
    );
  });

  test('a web photo whose name looks like the cover is still not its path', () {
    expect(
      _recipe(imageUrl: 'https://example.test/cover.jpg').hasOwnPhoto,
      isTrue,
    );
  });
}
