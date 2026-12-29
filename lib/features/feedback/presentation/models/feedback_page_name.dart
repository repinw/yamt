import 'package:go_router/go_router.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The pattern of the page that [router] shows, such as
/// `/home/recipe/:recipeId`. It never holds the id of the page.
String feedbackPagePattern(GoRouter router) {
  final shown = router.routerDelegate.currentConfiguration;
  if (shown.isEmpty) return '';
  // A pushed page carries its own matches; the outer path stays the one below.
  return switch (shown.last) {
    ImperativeRouteMatch(:final matches) => matches.fullPath,
    _ => shown.fullPath,
  };
}

/// The name of the page [pattern] in the app's language, or "diese Seite" for
/// a page without a name of its own.
String feedbackPageName(AppLocalizations l10n, String pattern) =>
    switch (pattern) {
      AppRoutes.homeDiary => l10n.homeCalories,
      AppRoutes.homeInventory => l10n.homeInventory,
      AppRoutes.homeProgress => l10n.homeProgress,
      AppRoutes.homeShopping => l10n.homeShopping,
      AppRoutes.homeSettings => l10n.homeSettings,
      AppRoutes.homeProfile => l10n.homeProfile,
      AppRoutes.homeKitchenUtensils => l10n.kitchenUtensilsPageTitle,
      _ when pattern.startsWith(AppRoutes.homeInventoryTemplates) =>
        l10n.homeCookbook,
      _ => l10n.feedbackThisPage,
    };

/// Whether shaking the phone asks for feedback on the page [pattern] (K3): on
/// every page of the app but the cooking mode and the recovery key, which must
/// not get into a picture; not on sign-in or onboarding.
bool canShakeForFeedback(String pattern) =>
    pattern.startsWith(AppRoutes.home) &&
    !const {
      AppRoutes.homeCook,
      AppRoutes.homeCookRun,
      AppRoutes.homeCookRunEdit,
      AppRoutes.homeFreeCooking,
      AppRoutes.homeSettingsRecoveryKey,
    }.contains(pattern);
