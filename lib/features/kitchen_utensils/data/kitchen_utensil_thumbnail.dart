import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Edge length in pixels of the largest utensil thumbnail.
const int kitchenUtensilThumbnailSize = 256;

const int _thumbnailJpegQuality = 80;

/// Makes the small square thumbnail bytes of a utensil photo.
typedef KitchenUtensilThumbnailMaker = Future<Uint8List> Function(
  Uint8List bytes,
);

/// Cuts the middle square out of a photo, scales it down to at most
/// [kitchenUtensilThumbnailSize] pixels and encodes it as JPEG.
///
/// Throws a [FormatException] when [bytes] are no image.
Future<Uint8List> makeKitchenUtensilThumbnail(Uint8List bytes) async {
  final result = await compute(
    _makeThumbnailInIsolate,
    TransferableTypedData.fromList([bytes]),
  );
  if (result == null) {
    throw const FormatException('The utensil photo is no image.');
  }
  return result.materialize().asUint8List();
}

@pragma('vm:entry-point')
TransferableTypedData? _makeThumbnailInIsolate(
  TransferableTypedData transferable,
) {
  final photo = img.decodeImage(transferable.materialize().asUint8List());
  if (photo == null) {
    return null;
  }
  final side = math.min(photo.width, photo.height);
  final square = img.copyCrop(
    photo,
    x: (photo.width - side) ~/ 2,
    y: (photo.height - side) ~/ 2,
    width: side,
    height: side,
  );
  final thumbnail = side > kitchenUtensilThumbnailSize
      ? img.copyResize(
          square,
          width: kitchenUtensilThumbnailSize,
          height: kitchenUtensilThumbnailSize,
          interpolation: img.Interpolation.average,
        )
      : square;
  return TransferableTypedData.fromList([
    Uint8List.fromList(
      img.encodeJpg(thumbnail, quality: _thumbnailJpegQuality),
    ),
  ]);
}
