import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

/// Photo size, expected small picture size.
const _rows = <(int, int, int)>[
  (1600, 1200, 640),
  (1200, 1600, 640),
  (1600, 1600, 640),
  (640, 640, 640),
  (800, 600, 600),
  (600, 800, 600),
  (256, 256, 256),
  (100, 100, 100),
];

void main() {
  for (final (width, height, side) in _rows) {
    testWidgets(
      'U10: $width x $height photo gives a $side x $side small picture',
      (tester) async {
        final setup = await createSetup(tester);
        final photo = markedJpeg(width, height);
        await openPage(tester, setup);

        await addUtensil(tester, setup, photo: photo);
        await settleUntilSmallPicture(tester, setup, photo);

        final full = setup.pathOfBytes(photo);
        expect(full, isNotNull, reason: 'the full photo is not stored');
        final small = setup.besides(full!);
        expect(small, hasLength(1), reason: 'no small picture stored');
        final decoded = decodePicture(setup.fake.contents[small.single]);
        expect(decoded, isNotNull, reason: 'the small picture is no image');
        expect(
          (decoded!.width, decoded.height),
          (side, side),
          reason: 'wrong size of the small picture',
        );
        // Corners are sampled a few pixels inside. Cut from the middle: the
        // red margins and the red marker of the photo are gone. The whole
        // photo (square): the marker shows in the top left.
        const inset = 5;
        final far = side - 1 - inset;
        final isSquare = width == height;
        expect(dominantColor(decoded, side ~/ 2, side ~/ 2), 'green');
        expect(
          dominantColor(decoded, inset, inset),
          isSquare ? 'red' : 'green',
          reason: 'top left corner',
        );
        expect(
          dominantColor(decoded, far, inset),
          'green',
          reason: 'top right',
        );
        expect(
          dominantColor(decoded, inset, far),
          'green',
          reason: 'bottom left',
        );
        expect(
          dominantColor(decoded, far, far),
          'green',
          reason: 'bottom right',
        );
      },
    );
  }
}
