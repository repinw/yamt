import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/diary/presentation/widgets/progress_photo_capture_sheet.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/progress/presentation/progress_photo_compare_page.dart';
import 'package:yamt/features/progress/presentation/progress_photo_edit_flow.dart';
import 'package:yamt/features/progress/presentation/progress_photo_viewer_page.dart';
import 'package:yamt/features/progress/presentation/progress_photos_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_move_sheet.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_pose_chips.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_section.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/helpers/fake_progress_photo_repository.dart';
import '../../test/helpers/progress_photo_harness.dart';
import '../../test/helpers/progress_source_overrides.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Fortschritt opens all photos, moves one, deletes one, and compares '
    'before and after',
    (tester) async {
      final settings = FakeCalorieSettingsRepository(
        initialSettings: progressSettings(),
      );
      addTearDown(settings.dispose);
      final calorieLog = FakeCalorieLogRepository(
        initialEntries: progressEntries(),
      );
      addTearDown(calorieLog.dispose);
      final photos = FakeProgressPhotoRepository(
        photos: progressPhotoExamples(),
      );
      addTearDown(photos.dispose);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: ProgressPage()),
          ),
          GoRoute(
            path: AppRoutes.homeProgressPhotos,
            builder: (context, state) => const ProgressPhotosPage(),
          ),
          GoRoute(
            path: AppRoutes.homeProgressPhotoViewer,
            builder: (context, state) => ProgressPhotoViewerPage(
              photoId: state
                  .uri
                  .queryParameters[AppRoutes.homeProgressPhotoIdParam]!,
            ),
          ),
          GoRoute(
            path: AppRoutes.homeProgressPhotoCompare,
            builder: (context, state) => ProgressPhotoComparePage(
              poseName: state
                  .uri
                  .queryParameters[AppRoutes.homeProgressPhotoPoseParam],
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: progressSourceOverrides(
            settingsRepository: settings,
            calorieLog: calorieLog,
            photos: photos,
          ),
          child: MaterialApp.router(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.side)),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.side)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ProgressPhotoSection.addKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ProgressPhotoSection.addKey));
      await tester.pumpAndSettle();
      expect(find.byType(ProgressPhotoCaptureSheet), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(
              find.byKey(
                ProgressPhotoCaptureSheet.poseKey(ProgressPhotoPose.side),
              ),
            )
            .selected,
        isTrue,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(ProgressPhotoCaptureSheet), findsNothing);

      await tester.ensureVisible(find.byKey(ProgressPhotoSection.allKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ProgressPhotoSection.allKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ProgressPhotosPage.photoKey('mid')), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(ProgressPhotosPage.photoKey('mid')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ProgressPhotosPage.photoKey('mid')));
      await tester.pumpAndSettle();
      expect(find.byType(ProgressPhotoViewerPage), findsOneWidget);

      await tester.tap(find.byKey(ProgressPhotoViewerPage.moveKey));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.back)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ProgressPhotoMoveSheet.moveKey));
      await tester.pumpAndSettle();
      expect(
        photos.photos.singleWhere((photo) => photo.id == 'mid').pose,
        ProgressPhotoPose.back,
      );

      await tester.tap(find.byKey(ProgressPhotoViewerPage.deleteKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(progressPhotoConfirmKey));
      await tester.pumpAndSettle();
      expect(find.byType(ProgressPhotoViewerPage), findsNothing);
      expect(find.byKey(ProgressPhotosPage.photoKey('mid')), findsNothing);
      expect(photos.photos.map((photo) => photo.id), ['old', 'new', 'side']);

      router.pop();
      await tester.pumpAndSettle();
      // Over all goals the front pose still has two photos, so Vergleichen is
      // enabled; the current goal alone holds only one.
      final allChip = find.byKey(
        ProgressScopeSwitch.chipKey(ProgressScope.all),
      );
      await tester.ensureVisible(allChip);
      await tester.pumpAndSettle();
      await tester.tap(allChip);
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.front)),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ProgressPhotoPoseChips.poseKey(ProgressPhotoPose.front)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ProgressPhotoSection.compareKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ProgressPhotoSection.compareKey));
      await tester.pumpAndSettle();

      final slider = find.byKey(ProgressPhotoComparePage.sliderKey);
      await tester.scrollUntilVisible(slider, 300);
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(slider).value, 0.5);
      await tester.drag(slider, const Offset(100, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(slider).value, greaterThan(0.5));
      expect(tester.takeException(), isNull);
    },
  );
}
