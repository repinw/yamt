import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/photo_jpeg.dart';

part 'feedback_picture_picker.g.dart';

/// Lets the user pick a picture; `null` when they pick none.
typedef FeedbackPicturePicker = Future<Uint8List?> Function();

/// Picks a picture for feedback from the gallery.
@riverpod
FeedbackPicturePicker feedbackPicturePicker(Ref ref) => _pickFromGallery;

Future<Uint8List?> _pickFromGallery() async {
  // The platform scales and re-encodes first, which also turns HEIC photos
  // into pictures that the app can read.
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: photoMaxSide.toDouble(),
    maxHeight: photoMaxSide.toDouble(),
    requestFullMetadata: false,
  );
  return await file?.readAsBytes();
}
