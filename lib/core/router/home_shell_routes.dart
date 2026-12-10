import 'package:go_router/go_router.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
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
