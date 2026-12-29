import 'package:go_router/go_router.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/auth/presentation/recovery_key_page.dart';
import 'package:yamt/features/feedback/presentation/feedback_reports_page.dart';
import 'package:yamt/features/household/presentation/household_page.dart';
import 'package:yamt/features/settings/presentation/pages/account_page.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/features/settings/presentation/profile_page.dart';
import 'package:yamt/features/settings/presentation/settings_custom_colors_page.dart';
import 'package:yamt/features/settings/presentation/settings_sources_page.dart';

/// Builds the routes of the settings and the pages opened from them.
List<RouteBase> buildSettingsRoutes() {
  return [
    GoRoute(
      path: AppRoutes.homeSettings,
      builder: (context, state) => SettingsPage(
        revealAppearance:
            state.uri.queryParameters[AppRoutes.homeSettingsSectionParam] ==
            AppRoutes.homeSettingsSectionAppearance,
      ),
    ),
    GoRoute(
      path: AppRoutes.homeProfile,
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: AppRoutes.homeSettingsAccount,
      builder: (context, state) => const AccountPage(),
    ),
    GoRoute(
      path: AppRoutes.homeSettingsRecoveryKey,
      builder: (context, state) => const RecoveryKeyPage(),
    ),
    GoRoute(
      path: AppRoutes.homeSettingsCustomColors,
      builder: (context, state) => const SettingsCustomColorsPage(),
    ),
    GoRoute(
      path: AppRoutes.homeSettingsSources,
      builder: (context, state) => const SettingsSourcesPage(),
    ),
    GoRoute(
      path: AppRoutes.homeFeedback,
      builder: (context, state) => const FeedbackReportsPage(),
    ),
    GoRoute(
      path: AppRoutes.homeSettingsHousehold,
      builder: (context, state) => const HouseholdPage(),
    ),
    GoRoute(
      path: AppRoutes.householdJoinLink,
      redirect: (context, state) => AppRoutes.homeSettingsHousehold,
    ),
  ];
}
