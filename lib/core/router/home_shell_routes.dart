import 'package:go_router/go_router.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/diary/presentation/diary_meal_page.dart';
import 'package:yamt/features/diary/presentation/diary_page.dart';
import 'package:yamt/features/home/home_page.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_draft_resume_hint.dart';

/// Builds the home navigation shell route with bottom-bar tab branches.
StatefulShellRoute buildHomeShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        HomePage(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.homeInventory,
            builder: (context, state) => InventoryPage(
              includeHomeShellChrome: true,
              header: const ReceiptDraftResumeHint(),
              openMealId:
                  state.uri.queryParameters[AppRoutes.homeInventoryMealParam],
              openedAfterCooking: state.uri.queryParameters.containsKey(
                AppRoutes.homeInventoryAfterCookingParam,
              ),
            ),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.homeDiary,
            builder: (context, state) =>
                const DiaryPage(includeHomeShellChrome: true),
            routes: [
              GoRoute(
                path: AppRoutes.homeDiaryMealSegment,
                // A name that is no meal time, such as one from an old link,
                // shows the diary.
                redirect: (context, state) =>
                    MealType.values.asNameMap().containsKey(
                      state.pathParameters[AppRoutes.homeDiaryMealParam],
                    )
                    ? null
                    : AppRoutes.homeDiary,
                builder: (context, state) => DiaryMealPage(
                  meal: MealType.values.byName(
                    state.pathParameters[AppRoutes.homeDiaryMealParam]!,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.homeInventoryTemplates,
            builder: (context, state) => const CookbookPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.homeProgress,
            builder: (context, state) => const ProgressPage(),
          ),
        ],
      ),
    ],
  );
}
