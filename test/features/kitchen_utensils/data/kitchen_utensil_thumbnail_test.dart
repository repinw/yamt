import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';

void main() {
  test(
    'a wide photo becomes a small square JPEG cut from its middle',
    () async {
      final photo = img.Image(width: 1600, height: 1200);
      img.fill(photo, color: img.ColorRgb8(200, 40, 40));
      final bytes = Uint8List.fromList(img.encodeJpg(photo, quality: 90));

      final thumbnail = await makeKitchenUtensilThumbnail(bytes);

      final decoded = img.decodeJpg(thumbnail)!;
      expect(decoded.width, kitchenUtensilThumbnailSize);
      expect(decoded.height, kitchenUtensilThumbnailSize);
      expect(thumbnail.length, lessThan(bytes.length));
    },
  );

  test('a photo smaller than the thumbnail is not enlarged', () async {
    final photo = img.Image(width: 120, height: 80);
    final bytes = Uint8List.fromList(img.encodeJpg(photo));

    final thumbnail = await makeKitchenUtensilThumbnail(bytes);

    final decoded = img.decodeJpg(thumbnail)!;
    expect(decoded.width, 80);
    expect(decoded.height, 80);
  });

  test('bytes that are no image fail', () async {
    await expectLater(
      makeKitchenUtensilThumbnail(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<FormatException>()),
    );
  });
}
