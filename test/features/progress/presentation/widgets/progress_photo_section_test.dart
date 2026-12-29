import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_pose_chips.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_section.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_tile.dart';
import 'package:yamt/l10n/app_localizations_de.dart';

import '../../../../helpers/app_font_test_utils.dart';
import '../../../../helpers/fake_progress_photo_repository.dart';
import '../../../../helpers/progress_photo_harness.dart';

Future<void> _pump(
  WidgetTester tester, {
  required FakeProgressPhotoRepository photos,
  ProgressScope scope = ProgressScope.all,
}) async {
  await pumpProgressPhotoHarness(
    tester,
    home: ProgressPhotoSection(scope: scope),
    photos: photos,
    stubRoutes: [
      AppRoutes.homeProgressPhotos,
      AppRoutes.homeProgressPhotoCompare,
    ],
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('shows the empty state with a button to add a photo', (
    tester,
  ) async {
    await _pump(tester, photos: FakeProgressPhotoRepository());

    expect(find.byKey(ProgressPhotoSection.addKey), findsOneWidget);
    expect(find.byKey(ProgressPhotoSection.allKey), findsNothing);
    expect(find.byKey(ProgressPhotoSection.compareKey), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a goal without photos still links to all photos', (
    tester,
  ) async {
    await _pump(
      tester,
      scope: ProgressScope.goal,
      photos: FakeProgressPhotoRepository(
        // The current goal starts on 7 September.
        photos: progressPhotoExamples()
            .where((photo) => photo.id == 'old')
            .toList(),
      ),
    );

    expect(find.byKey(ProgressPhotoSection.addKey), findsOneWidget);
    expect(find.byKey(ProgressPhotoSection.allKey), findsOneWidget);
    expect(find.byKey(ProgressPhotoSection.compareKey), findsNothing);
  });

  testWidgets('a past goal offers no button to add a photo', (tester) async {
    await _pump(
      tester,
      scope: const ProgressPastGoalScope(1),
      photos: FakeProgressPhotoRepository(),
    );

    expect(find.byKey(ProgressPhotoSection.addKey), findsNothing);
    expect(
      find.text(AppLocalizationsDe().progressPhotosEmptyPastGoal),
      findsOneWidget,
    );
  });

  testWidgets('shows the first photo as before and the newest as after', (
    tester,
  ) async {
    await _pump(
      tester,
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
    );

    expect(find.byKey(ProgressPhotoSection.addKey), findsOneWidget);
    expect(find.textContaining('86,0 kg'), findsOneWidget);
    expect(find.textContaining('82,0 kg'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the goal scope starts at the goal start', (tester) async {
    await _pump(
      tester,
      scope: ProgressScope.goal,
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
    );

    expect(find.text('10. Sept.'), findsOneWidget);
    expect(find.textContaining('86,0 kg'), findsNothing);
  });

  testWidgets('a pose with one photo leaves the after frame empty', (
    tester,
  ) async {
    await _pump(
      tester,
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
    );

    await tester.tap(
      find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.side)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(ProgressPhotoTile.emptyHintKey), findsOneWidget);
    expect(find.text('20. Sept.'), findsOneWidget);
  });

  testWidgets('the buttons open all photos and the comparison of the pose', (
    tester,
  ) async {
    final router = await pumpProgressPhotoHarness(
      tester,
      home: const ProgressPhotoSection(scope: ProgressScope.all),
      photos: FakeProgressPhotoRepository(
        photos: [
          ...progressPhotoExamples(),
          // A second side photo, so that Seitlich can be compared.
          ProgressPhoto(
            id: 'side2',
            day: DateTime(2026, 9, 22),
            pose: ProgressPhotoPose.side,
          ),
        ],
      ),
      stubRoutes: [
        AppRoutes.homeProgressPhotos,
        AppRoutes.homeProgressPhotoCompare,
      ],
    );

    await tester.tap(find.byKey(ProgressPhotoSection.allKey));
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.homeProgressPhotos), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.side)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ProgressPhotoSection.compareKey));
    await tester.pumpAndSettle();
    expect(
      find.text(
        AppRoutes.homeProgressPhotoComparePath(pose: 'side', scope: 'all'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the button row keeps its place when a pose has no photo', (
    tester,
  ) async {
    await pumpProgressPhotoHarness(
      tester,
      home: Theme(
        data: AppTheme.light(),
        child: const ProgressPhotoSection(scope: ProgressScope.all),
      ),
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
    );
    final row = find.byKey(ProgressPhotoSection.compareKey);
    final withPhotos = tester.getTopLeft(row).dy;

    await tester.tap(
      find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.back)),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(row).dy, withPhotos);
  });
}
