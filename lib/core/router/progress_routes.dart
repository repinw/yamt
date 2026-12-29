import 'package:go_router/go_router.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/data_export/presentation/data_export_page.dart';
import 'package:yamt/features/progress/presentation/progress_before_after_page.dart';
import 'package:yamt/features/progress/presentation/progress_photo_compare_page.dart';
import 'package:yamt/features/progress/presentation/progress_photo_viewer_page.dart';
import 'package:yamt/features/progress/presentation/progress_photos_page.dart';
import 'package:yamt/features/progress/presentation/progress_tdee_page.dart';
import 'package:yamt/features/progress/presentation/progress_training_page.dart';
import 'package:yamt/features/progress/presentation/progress_week_page.dart';
import 'package:yamt/features/progress/presentation/progress_weight_page.dart';
import 'package:yamt/features/progress/presentation/progress_weights_page.dart';

/// Builds the routes of the pages behind the Fortschritt tiles and the pages
/// opened from them.
List<RouteBase> buildProgressRoutes() {
  return [
    GoRoute(
      path: AppRoutes.homeProgressWeight,
      builder: (context, state) =>
          ProgressWeightPage(scopeName: _scopeName(state)),
    ),
    GoRoute(
      path: AppRoutes.homeProgressTdee,
      builder: (context, state) =>
          ProgressTdeePage(scopeName: _scopeName(state)),
    ),
    GoRoute(
      path: AppRoutes.homeProgressWeek,
      builder: (context, state) => const ProgressWeekPage(),
    ),
    GoRoute(
      path: AppRoutes.homeProgressBeforeAfter,
      builder: (context, state) =>
          ProgressBeforeAfterPage(scopeName: _scopeName(state)),
    ),
    GoRoute(
      path: AppRoutes.homeProgressTraining,
      builder: (context, state) =>
          ProgressTrainingPage(scopeName: _scopeName(state)),
    ),
    GoRoute(
      path: AppRoutes.homeProgressPhotos,
      builder: (context, state) => const ProgressPhotosPage(),
    ),
    GoRoute(
      path: AppRoutes.homeProgressWeights,
      builder: (context, state) => const ProgressWeightsPage(),
    ),
    GoRoute(
      path: AppRoutes.homeProgressExport,
      builder: (context, state) => const DataExportPage(),
    ),
    GoRoute(
      path: AppRoutes.homeProgressPhotoViewer,
      builder: (context, state) => ProgressPhotoViewerPage(
        photoId:
            state.uri.queryParameters[AppRoutes.homeProgressPhotoIdParam] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.homeProgressPhotoCompare,
      builder: (context, state) => ProgressPhotoComparePage(
        poseName:
            state.uri.queryParameters[AppRoutes.homeProgressPhotoPoseParam],
        scopeName:
            state.uri.queryParameters[AppRoutes.homeProgressPhotoScopeParam],
      ),
    ),
  ];
}

String? _scopeName(GoRouterState state) =>
    state.uri.queryParameters[AppRoutes.homeProgressPhotoScopeParam];
