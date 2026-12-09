import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_pose_chips.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_section.dart';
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

  testWidgets('the empty goal scope still links to all photos', (tester) async {
    await _pump(
      tester,
      scope: ProgressScope.goal,
      photos: FakeProgressPhotoRepository(),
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
    expect(find.byKey(ProgressPhotoSection.allKey), findsOneWidget);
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

  // ASSUMPTION (night shift 2026-12-09, user confirms): a past goal gets no
  // add button even with photos, as in the empty state.
  testWidgets('a past goal with photos offers no button to add a photo', (
    tester,
  ) async {
    await _pump(
      tester,
      scope: const ProgressPastGoalScope(1),
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
    );

    expect(find.byKey(ProgressPhotoSection.addKey), findsNothing);
  });

  // ASSUMPTION (night shift 2026-12-09, user confirms): the add button is
  // icon-only; its tooltip carries the label "Foto hinzufügen".
  testWidgets('the add button with photos has the tooltip Foto hinzufügen', (
    tester,
  ) async {
    await _pump(
      tester,
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
    );

    expect(
      find.descendant(
        of: find.byKey(ProgressPhotoSection.addKey),
        matching: find.byTooltip(AppLocalizationsDe().progressPhotosAdd),
      ),
      findsOneWidget,
    );
    expect(AppLocalizationsDe().progressPhotosAdd, 'Foto hinzufügen');
  });

  testWidgets('the photo row fits 320 dp at text scale 1.3', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // Real glyph widths: the test default font is one em wide per character.
    await pumpProgressPhotoHarness(
      tester,
      home: Theme(
        data: AppTheme.light(),
        child: const ProgressPhotoSection(scope: ProgressScope.all),
      ),
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
      stubRoutes: [
        AppRoutes.homeProgressPhotos,
        AppRoutes.homeProgressPhotoCompare,
      ],
    );
    tester.view.physicalSize = const Size(960, 4000);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final compare = find.descendant(
      of: find.byKey(ProgressPhotoSection.compareKey),
      matching: find.text(AppLocalizationsDe().progressPhotosCompare),
    );
    final paragraph = tester.renderObject<RenderParagraph>(compare);
    expect(
      paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: paragraph.text.toPlainText().length,
        ),
      ),
      hasLength(1),
    );
  });

  testWidgets('the goal scope starts at the goal start', (tester) async {
    await _pump(
      tester,
      scope: ProgressScope.goal,
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
    );

    expect(find.textContaining('10. Sept. 2026 ·'), findsOneWidget);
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

    expect(find.text('–'), findsWidgets);
    expect(find.textContaining('20. Sept. 2026'), findsOneWidget);
  });

  testWidgets('the buttons open all photos and the comparison of the pose', (
    tester,
  ) async {
    final router = await pumpProgressPhotoHarness(
      tester,
      home: const ProgressPhotoSection(scope: ProgressScope.all),
      photos: FakeProgressPhotoRepository(photos: progressPhotoExamples()),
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
}
