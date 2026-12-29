import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/core/theme/app_themes.dart';
import 'package:yamt/core/theme/native_theme_mode.dart';
import 'package:yamt/core/widgets/keyboard_back_scope.dart';
import 'package:yamt/core/widgets/keyboard_done_bar.dart';
import 'package:yamt/core/widgets/offline_banner.dart';
import 'package:yamt/features/app_update/application/'
    'app_client_version_record.dart';
import 'package:yamt/features/app_update/presentation/widgets/'
    'app_update_hint_listener.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_assignment_listener.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/shared_recipe_listener.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_pace_notification_listener.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_shake_listener.dart';
import 'package:yamt/features/home_widget/application/'
    'home_widget_click_action_provider.dart';
import 'package:yamt/features/home_widget/presentation/controllers/'
    'home_widget_sync_controller.dart';
import 'package:yamt/features/household/data/item_icon_choice_repository_provider.dart';
import 'package:yamt/features/household/presentation/widgets/household_access_lost_listener.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_snapshots_migration.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/widgets/plan_shortage_reminder_listener.dart';
import 'package:yamt/features/inventory/presentation/widgets/recipe_reminder_plan_listener.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/'
    'cook_timer_alarm_listener.dart';
import 'package:yamt/features/product_search_hub/application/'
    'pending_photo_upload_retry.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/scanner/presentation/shared/shared_receipt_listener.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';
import 'package:yamt/features/settings/presentation/controllers/item_icon_requests_controller.dart';
import 'package:yamt/features/whats_new/presentation/widgets/whats_new_listener.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Root application widget.
class YAMT extends ConsumerStatefulWidget {
  /// Creates app root.
  const new({super.key}); // coverage:ignore-line

  @override
  ConsumerState<YAMT> createState() => _YAMTState();
}

class _YAMTState extends ConsumerState<YAMT> {
  ProviderSubscription<ItemIconChoiceRepository>? _iconChoicesSubscription;
  ProviderSubscription<bool?>? _iconRequestsSubscription;
  ProviderSubscription<AsyncValue<List<InventoryItem>>>?
  _inventoryWarmupSubscription;
  ProviderSubscription<void>? _inventoryWriterWarmupSubscription;
  ProviderSubscription<AsyncValue<List<PreparedMeal>>>?
  _preparedMealsWarmupSubscription;
  ProviderSubscription<void>? _preparedMealsWriterWarmupSubscription;
  ProviderSubscription<AsyncValue<void>>? _templateMigrationSubscription;
  ProviderSubscription<AsyncValue<ProductSearchHubInitialIntent>>?
  _homeWidgetClickSubscription;
  ProviderSubscription<void>? _homeWidgetSyncSubscription;
  ProviderSubscription<ThemeMode>? _nativeThemeModeSubscription;
  ProviderSubscription<AsyncValue<void>>? _clientVersionSubscription;
  ProviderSubscription<AsyncValue<void>>? _photoUploadRetrySubscription;

  @override
  void initState() {
    super.initState();
    // Before the warmup: no name of an item is asked from the icon server
    // before the own choices are read.
    _iconChoicesSubscription ??= ref.listenManual<ItemIconChoiceRepository>(
      itemIconChoiceRepositoryProvider,
      (_, repository) =>
          ref.read(itemIconsProvider.notifier).useChoices(repository),
      fireImmediately: true,
    );
    // Before the warmup too: no name leaves the phone unless the account's
    // choice reads as on. It is null until then, also for another account.
    _iconRequestsSubscription ??= ref.listenManual<bool?>(
      itemIconRequestsControllerProvider,
      (_, enabled) => ref
          .read(itemIconsProvider.notifier)
          .allowAsking(allowed: enabled ?? false),
      fireImmediately: true,
    );
    _startInventoryWarmup();
    _startHomeWidgetSync();
    // Saves the app version of this device for every signed-in user.
    _clientVersionSubscription ??= ref.listenManual<AsyncValue<void>>(
      appClientVersionRecordProvider,
      _keepProviderWarm,
    );
    // Uploads the photos that an earlier upload left on this device.
    _photoUploadRetrySubscription ??= ref.listenManual<AsyncValue<void>>(
      pendingPhotoUploadRetryProvider,
      _keepProviderWarm,
    );
    // Once at start, for a choice saved before the launch screen followed it,
    // and on every change.
    _nativeThemeModeSubscription ??= ref.listenManual<ThemeMode>(
      appThemesProvider.select((themes) => themes.mode),
      (_, mode) => unawaited(applyNativeThemeMode(mode)),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _iconChoicesSubscription?.close();
    _iconRequestsSubscription?.close();
    _inventoryWarmupSubscription?.close();
    _inventoryWriterWarmupSubscription?.close();
    _preparedMealsWarmupSubscription?.close();
    _preparedMealsWriterWarmupSubscription?.close();
    _templateMigrationSubscription?.close();
    _homeWidgetClickSubscription?.close();
    _homeWidgetSyncSubscription?.close();
    _nativeThemeModeSubscription?.close();
    _clientVersionSubscription?.close();
    _photoUploadRetrySubscription?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themes = ref.watch(appThemesProvider);

    return MaterialApp.router(
      title: 'YAMT',
      debugShowCheckedModeBanner: false,
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: themes.mode,
      routerConfig: router,
      // Above the router, so the system back closes an open keyboard
      // before it reaches a page.
      builder: (context, child) => KeyboardBackScope(
        child: KeyboardDoneBar(
          child: OfflineBanner(
            child: ReceiptAnalysisBar(
              child: AppUpdateHintListener(
                child: WhatsNewListener(
                  child: PlanShortageReminderListener(
                    child: DiaryPaceNotificationListener(
                      child: CookTimerAlarmListener(
                        child: SharedReceiptListener(
                          child: SharedRecipeListener(
                            child: RecipeAssignmentListener(
                              child: RecipeReminderPlanListener(
                                child: HouseholdAccessLostListener(
                                  child: FeedbackShakeListener(
                                    child: child ?? const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }

  void _startInventoryWarmup() {
    _inventoryWarmupSubscription ??= ref
        .listenManual<AsyncValue<List<InventoryItem>>>(
          inventoryItemsProvider,
          _keepProviderWarm,
          fireImmediately: true,
        );
    // The writer keeps its undo state between calls.
    _inventoryWriterWarmupSubscription ??= ref.listenManual<void>(
      inventoryItemsControllerProvider,
      _keepProviderWarm,
    );
    _preparedMealsWarmupSubscription ??= ref
        .listenManual<AsyncValue<List<PreparedMeal>>>(
          preparedMealsProvider,
          _keepProviderWarm,
          fireImmediately: true,
        );
    _preparedMealsWriterWarmupSubscription ??= ref.listenManual<void>(
      preparedMealsControllerProvider,
      _keepProviderWarm,
    );
    _startTemplateMigration();
  }

  // Temporary migration, added in 3.12.0: removed in 3.15.0.
  void _startTemplateMigration() {
    _templateMigrationSubscription ??= ref.listenManual<AsyncValue<void>>(
      preparedMealTemplatesMigrationProvider,
      _keepProviderWarm,
      fireImmediately: true,
    );
  }

  void _keepProviderWarm<T>(T? previous, T next) {}

  void _startHomeWidgetSync() {
    // Auto-dispose sync controller: this listener keeps it and its
    // ref.listen subscriptions active for the app's lifetime, the same way
    // the warmups above do.
    _homeWidgetSyncSubscription ??= ref.listenManual<void>(
      homeWidgetSyncControllerProvider,
      _keepProviderWarm,
    );
    _homeWidgetClickSubscription ??= ref
        .listenManual<AsyncValue<ProductSearchHubInitialIntent>>(
          homeWidgetClickActionProvider,
          _openHomeWidgetQuickAction,
        );
  }

  void _openHomeWidgetQuickAction(
    AsyncValue<ProductSearchHubInitialIntent>? previous,
    AsyncValue<ProductSearchHubInitialIntent> next,
  ) {
    final intent = next.asData?.value;
    if (intent == null) {
      return;
    }
    final context = ref.read(navigatorKeyProvider).currentContext;
    if (context == null || !context.mounted) {
      return;
    }
    final now = ref.read(clockProvider)();
    unawaited(
      context.push<void>(
        AppRoutes.homeProductSearchHub,
        extra: ProductSearchHubRouteArgs.diary(
          initialIntent: intent,
          preselectedMealType: MealType.defaultForDateTime(now),
          preselectedLoggedAt: now,
        ),
      ),
    );
  }
}
