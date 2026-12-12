import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_image_url_provider.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';

import '../../../helpers/fake_kitchen_utensil_photo_repository.dart';

void main() {
  test('kitchenUtensilImageUrlProvider resolves the photo URL', () async {
    final container = ProviderContainer(
      overrides: [
        kitchenUtensilPhotoRepositoryProvider.overrideWithValue(
          FakeKitchenUtensilPhotoRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final url = await container.read(
      kitchenUtensilImageUrlProvider('households/household-1/pot.jpg').future,
    );

    expect(url, 'https://example.test/households/household-1/pot.jpg');
  });
}
