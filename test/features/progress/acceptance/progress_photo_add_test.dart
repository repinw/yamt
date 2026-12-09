import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/diary/presentation/widgets/progress_photo_capture_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/progress_photo_frame.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_pose_chips.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_section.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_progress_photo_repository.dart';
import '../../../helpers/progress_photo_harness.dart';

/// Photos of the pose "Vorne" only.
List<ProgressPhoto> _frontOnly() => progressPhotoExamples()
    .where((photo) => photo.pose == ProgressPhotoPose.front)
    .toList();

Future<void> _pump(
  WidgetTester tester, {
  required FakeProgressPhotoRepository photos,
  ProgressScope scope = ProgressScope.all,
}) => pumpProgressPhotoHarness(
  tester,
  // The app theme and real glyph widths, as on a phone.
  home: Theme(
    data: AppTheme.light(),
    child: ProgressPhotoSection(scope: scope),
  ),
  photos: photos,
  stubRoutes: [
    AppRoutes.homeProgressPhotos,
    AppRoutes.homeProgressPhotoCompare,
  ],
);

Future<void> _choosePose(WidgetTester tester, ProgressPhotoPose pose) async {
  await tester.tap(find.byKey(ProgressPhotoPoseChips.poseKey(pose)));
  await tester.pumpAndSettle();
}

Future<void> _tapAdd(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(ProgressPhotoSection.addKey));
  await tester.tap(find.byKey(ProgressPhotoSection.addKey));
  await tester.pumpAndSettle();
}

bool _sheetPoseSelected(WidgetTester tester, ProgressPhotoPose pose) => tester
    .widget<ChoiceChip>(find.byKey(ProgressPhotoCaptureSheet.poseKey(pose)))
    .selected;

void _expectSheetPose(WidgetTester tester, ProgressPhotoPose pose) {
  expect(find.byType(ProgressPhotoCaptureSheet), findsOneWidget);
  for (final other in ProgressPhotoPose.values) {
    expect(_sheetPoseSelected(tester, other), other == pose, reason: '$other');
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final scope in [ProgressScope.all, ProgressScope.goal]) {
    testWidgets('K1: add button with photos next to Alle Fotos and '
        'Vergleichen (${scope.name})', (tester) async {
      await _pump(
        tester,
        scope: scope,
        photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
      );

      final add = find.byKey(ProgressPhotoSection.addKey);
      expect(add, findsOneWidget);
      expect(
        find.descendant(
          of: add,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Icon &&
                (w.icon == Icons.add_a_photo_outlined ||
                    w.icon == Icons.add_a_photo_rounded ||
                    w.icon == Icons.add_a_photo),
          ),
        ),
        findsOneWidget,
      );
      final all = tester.getCenter(find.byKey(ProgressPhotoSection.allKey));
      final compare = tester.getCenter(
        find.byKey(ProgressPhotoSection.compareKey),
      );
      final addCenter = tester.getCenter(add);
      expect((addCenter.dy - all.dy).abs(), lessThan(8));
      expect((addCenter.dy - compare.dy).abs(), lessThan(8));
    });
  }

  for (final pose in ProgressPhotoPose.values) {
    testWidgets('K2: pose chip ${pose.name} opens the capture sheet with '
        '${pose.name} selected', (tester) async {
      await _pump(
        tester,
        photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
      );

      await _choosePose(tester, pose);
      await _tapAdd(tester);

      _expectSheetPose(tester, pose);
    });
  }

  testWidgets('K3: add button stays for a pose without photo and opens '
      'the sheet with Seitlich', (tester) async {
    await _pump(
      tester,
      photos: FakeProgressPhotoRepository(photos: _frontOnly()),
    );

    await _choosePose(tester, ProgressPhotoPose.side);

    expect(find.byKey(ProgressPhotoSection.addKey), findsOneWidget);
    await _tapAdd(tester);
    _expectSheetPose(tester, ProgressPhotoPose.side);
  });

  testWidgets('K4: a photo saved from the add button shows under Seitlich', (
    tester,
  ) async {
    final photos = FakeProgressPhotoRepository(
      photos: _frontOnly(),
      pickedImage: Uint8List.fromList([1, 2, 3]),
    );
    await _pump(tester, photos: photos);

    await _choosePose(tester, ProgressPhotoPose.side);
    await _tapAdd(tester);
    await tester.tap(find.byKey(ProgressPhotoCaptureSheet.galleryKey));
    await tester.pumpAndSettle();

    final saved = photos.photos.where((p) => p.pose == ProgressPhotoPose.side);
    expect(saved, hasLength(1));
    expect(find.byType(ProgressPhotoCaptureSheet), findsNothing);
    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.side)),
          )
          .selected,
      isTrue,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is ProgressPhotoFrame && w.photoId == saved.single.id,
      ),
      findsWidgets,
    );
  });
}
