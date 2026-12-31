# Diary Feature

Diary owns the daily log page, date selection, quick-eat buttons, logged meals,
the tile dashboard (budget, week, steps and food list among its tiles), and
diary-facing Burn Week and weekly check-in composition.

## Owns

- Diary page composition under `presentation/`.
- Diary date selection and other UI controllers under `presentation/`.
- Meal-section, nutrition, and balance adapters and the diary weekly
  check-in rules under `application/`.
- Diary dashboard cache persistence under `data/`.
- Diary-owned value objects under `domain/`.

## Does Not Own

- Raw calorie storage, goal calculation, or Burn Week persistence.
- Health Connect infrastructure or raw health services.
- Inventory storage, prepared meal storage, or inventory mutation logic.
- Home shell navigation chrome.

## Public Edge

- `presentation/diary_page.dart` is the main page.
- `presentation/widgets/diary_meals_section.dart` owns the meals logged on the
  selected day. Identical foods in one meal are
  merged into one row (`domain/diary_meal_entry_group.dart`) that expands to
  its single entries. A row that stands for several entries shows their count
  as a badge on its image and a small arrow right after its name. The macro
  line of every entry row (logged, planned, sub row) is F, K and E in fixed
  columns with whole grams; its text size does not grow above scale 1. The tiles'
  stable keys live in `diary_meals_section_keys.dart`
  (`DiaryMealsSectionKeys`).
  An entry with `nutritionEstimated` (a plan counted from a recipe's AI
  estimate) shows "≈ … kcal"; a group is estimated when any entry is. A
  recipe plan shows the recipe's picture and values, with "Geschätzt, noch
  nicht gekocht" while it counts the estimate and "Gekocht, im Vorrat" while
  it is linked to a cooked meal.
- `presentation/widgets/diary_plans_without_meal/` draws the section "Geplant": the
  plans of the day without a meal (`DiaryDayDashboardData.plansWithoutMeal`,
  `CalorieEntry.isWithoutMeal`).
- `presentation/widgets/diary_row_drag/` lifts a row on a hold and drops it on
  a meal. `DiaryRowDragScope` holds the drag, `DiaryDraggableRow` wraps a row,
  `DiaryMealDropZone` a meal. Without a scope, as on the meal page, rows do
  not lift. `presentation/diary_meal_move_flow.dart` saves the move with its
  message and undo.
- `presentation/widgets/diary_intro_host.dart` shows the one-time sheet "So
  geht dein Tagebuch" (`DiaryIntroController`) once nothing covers the diary.
- `presentation/diary_plan_accept_flow.dart` and
  `presentation/diary_plan_delete_flow.dart`: ticking off and deleting a plan
  (`acceptDiaryPlanFlow`, `deleteDiaryPlanFlow`). A plan that is linked to a
  cooking of several meals or pieces opens the sheet "Wie viel hast du genommen?"
  (`showDiaryTakenMealsSheet`, `DiaryTakenMealsSheet`): each meal with
  something left, its amount in portions or pieces, and the values of what is
  chosen. Diary owns the sheet; inventory saves what it returns
  (`RecipePlanTakeService`). One meal kept in portions is ticked off with one
  tap.
- `presentation/diary_entry_details_page.dart` (`DiaryEntryDetailsPage`,
  routed at `AppRoutes.homeCaloriesEntryDetailsPath`) shows one logged entry
  in the food label look of the Inventory eat page: header, nutrition label
  for the eaten amount, and the amount in a dock above the keyboard: number,
  portion list, the bin, and the main button (`diaryEntryDockAmount`, built
  on Inventory's `EatDockAmount`). The page opens with the keyboard closed.
  The main button saves a changed amount and closes the page; a move to another meal or day, "log
  again", and remove save at once, each with an undo. Changes run through
  `DiaryEntryDetailsFlow`; a changed amount goes through the Inventory
  `InventoryEntryAmountService`, so the stock follows in the same write.
  Remove runs through `DiaryEntryDeleteFlow`, which asks whether an entry
  that took stock gives it back to the Vorrat. Both use
  `DiaryEntryChangeController`. Bundles (prepared meals and combined foods)
  show their foods and have no dock. The plan page (`DiaryPlanDetailsPage`)
  uses the same dock; its bin removes the plan at once, with undo. Both pages
  show the head of the eat page (`EatHead`); for a recipe it carries the
  recipe picture (`eatRecipePicture`, `inventory`). Open plans count the lines of their
  Fassung (`inventory`), so "verplant" and "fehlt" follow the Fassung planned.
- `presentation/widgets/diary_meal_group/` and
  `presentation/widgets/diary_meals_section.dart` draw the food list tile in
  its views (#1015): "Liste" (meal headings and rows) and "Balken" (the
  default). "Mit Bildern" and "Tabelle" show greyed in the view choice
  (`diary_entries_view_picker.dart`) and cannot be chosen. In "Balken" all
  meal times stand in one card; an empty one is a single line, any other has
  a heading with a macro line, a kcal bar and an image row, which opened is
  replaced by the rows ("Gegessen", "Geplant", "Mahlzeit
  kopieren" with "Alle essen" beside it). They read
  `DiaryMealSection.barKcal`, `headingMacros` and `DiaryMealSection.empty`;
  sizes live in `core/constants/app_meal_view_constants.dart`.
- `presentation/diary_meal_page.dart` (`DiaryMealPage`, routed at
  `AppRoutes.homeDiaryMealPath`, a child of the diary route in the home shell)
  is the page of one meal time of the selected day: macro tiles, eaten and
  planned entries, the Inventory `EatLabelTable` (only with entries) and the switch "Gegessen |
  Mit Geplantem" (only with planned entries;
  `DiaryDayDashboardData.mealNutrition`), the day under the title when it is
  not today, and a fixed
  "Hinzufügen" that adds to this meal time and day through the side add menu.
  It has no bottom bar. It closes the side panel through
  `HomeShellMenuScope.isMenuOpen` and `closeMenu` of `core`.
- `presentation/controllers/diary_dashboard_layout_controller.dart` keeps the
  rule between the view "Balken" and the pace marker: the layout never shows
  "Balken" while the marker is off, turning the marker off switches the food
  list to "Liste", and choosing "Balken" or resetting the layout turns the
  marker on. The marker is on by default (key `diary_pace_marker_v2`; the old
  `diary_pace_marker_v1` is no longer read).
- `presentation/widgets/diary_steps_card/diary_steps_card.dart` is the
  tile "Schritte" and shows the steps of the day, with one slot per day of the run week that fills
  day by day. With a steps goal it names the goal and a line fills up to
  it. After a week that met the goal on average, today's card asks whether
  the goal goes up by 100 steps. "Einstellungen" in the tile menu opens
  `diary_steps_card_menu.dart` with the steps goal and the
  switch that takes the steps out of the diary again. Health owns the
  steps, their switch and the goal; the card shows nothing while the steps
  are off.
- `presentation/widgets/diary_dashboard/` owns the tile dashboard of a
  diary day (#930, #1061): the grid (`DiaryDashboard`) and its edit mode.
  Budget, week, steps and food list are tiles like the others. A long press
  on any tile starts edit mode and selects it: the tile gets a frame and a
  floating menu over the dimmed tiles (display, settings, stack, hide). The
  menu has a title row with a close "x" (`diary_dashboard_menu_title.dart`)
  and a shadow (`diary_dashboard_menu_shadow.dart`, a look exception), and
  it hides while a view or sheet opened from it is open. A tile without a
  background stands on the tile's whole width, its edit outline lies outside
  its box, and the budget card's rows reach past the tile's end for the
  pause button's tap area (`diary_budget_card/diary_budget_end_bleed.dart`).
  Tiles move by holding and dragging, resize at the frame corners, and
  stack: the tiles of a stack swipe, and each keeps its own display. A
  dropped small tile pins to its column, so two small tiles can stand one
  under the other. Every tile except the food list has a switch that turns
  its background off. In edit mode a "+" tile adds hidden tiles back, the
  edit bar offers reset and "Fertig", and a hint line explains tap and hold
  (`DiaryDashboardHintController`, shown until the first tap of the app
  run). Each tile's id, sizes and display modes are a
  `DiaryTileSpec` in `domain/diary_dashboard_tiles.dart`; a
  `DiaryDashboardTile` in `diary_dashboard_catalog.dart` adds its icon,
  names and builder, and the tiles with their shared parts (number, caption,
  ring, sparkline) live under `tiles/`. The layout
  (`domain/diary_dashboard_layout.dart`, packed by
  `domain/diary_dashboard_packing.dart`) is saved per user in the device
  preferences (`data/diary_dashboard_layout_repository.dart`) and resolved
  against the specs on every read, so new tiles sort themselves in.
  `presentation/diary_dashboard_flow.dart` shows a snack bar when a change
  was not saved.
- `presentation/widgets/diary_dashboard/diary_dashboard_bar_slot.dart`
  (`DiaryDashboardBarSlot`) is public UI for `features/home`: the home page
  wraps its bottom navigation in it, and while the diary is in edit mode the
  slot shows the edit bar in its place.
- `presentation/widgets/diary_budget_card/` owns the daily budget card
  (#907): the gold foil (#945, `HoloFoilCard` from `core/widgets`) when eaten
  plus open planned kcal land within 5 % of the target
  (`DiaryBudgetCardData.hitsTarget`), kcal and macro columns (protein, carbs,
  fat from the top; everywhere else the app names fat first, K74), "Nach
  Plan" above the big number (`diary_budget_after_plan_button.dart`), the
  round arrow on the card's lower edge that opens the details
  (`diary_budget_details_button.dart`), the words over the kcal bar
  (`diary_budget_bar_words.dart`), the big number
  (`diary_budget_big_text.dart`), the press scale
  (`diary_budget_press_scale.dart`) and spring motion
  (`core/utils/app_spring_curve.dart`), the
  training and pause toggles that set the day type through
  `DiaryDayTypeUpdater`, the ledger with the link to the budget sheet, the
  run week's day types, closing the day before, and the menu that
  "Einstellungen" of the tile menu opens (#928, in the sheet frame `showAppDashboardSheet` of core): the pace marker
  switch and the parts of the day (`DiaryMealShares`, `DiaryMealTimes`,
  saved on the device), which also set the meal headings' kcal against
  each meal's part. `DiaryBudgetCardData` (`presentation/models/`) maps
  `DiaryBalanceCardData` and the day's macros for it;
  `diary_burn_week_card/diary_balance_card.dart` loads it.
- `presentation/widgets/diary_week_card/diary_week_card.dart` (#911) is the
  week tile: seven day fields of
  the goal run that holds the shown day (fewer for a run that a new goal cut
  short). Each finished day fills like the kcal line against its budget; with
  the budget card's details open, numbers stand under the finished days.
  "Einstellungen" in the tile menu opens the Calories menu
  `showWeekBalanceMenu`; a tap on a day selects it. The card shows nothing in the
  mode "Aus" or without a run. Calories owns the mode and `WeekBalance`.
- The budget details sheet (`DiaryDailyBudgetDetailsData`) takes the
  carryover, the finished days before the shown day, the days left, and the
  safety-rule cut from that day of `WeekBalance`; it never computes them
  itself.
- The budget card offers "<Wochentag> abschließen" on a coming day only in the
  mode "Ausgleichen", only for tomorrow, and not when tomorrow starts a new
  run or is a pause day (`DiaryBudgetCardData.canClosePreviousDay`). Closing
  counts today as finished for every coming day of the run.
- `presentation/widgets/diary_pace_notification_listener.dart`
  (`DiaryPaceNotificationListener`) wraps the app in `lib/app.dart`: it
  keeps the free kcal notices (#971) scheduled through
  `core/device/local_notifications.dart`: one at the start of breakfast,
  lunch and dinner for today, and tomorrow's day-start notice, planned with
  tomorrow's real budget (`diaryPaceTomorrowTarget`, kept while it loads).
  It plans at app start, after every diary change, and on a language change,
  and moves today on when the app resumes. `DiaryPaceNotificationController`
  turns them on (the switch in the budget card menu,
  `diary_budget_card/diary_pace_notification_switch.dart`) and remembers
  which meal's notice came today. Channel `diary_pace`; ids
  `300000000 + meal index` in `MealType.sectionOrder` for today,
  `300000050` for tomorrow's day start, `300000099` for the debug build's
  test notice. `domain/diary_pace_notices.dart` computes the times and kcal;
  `diaryPaceNoticeDay` (`diary_pace_notice_day_provider.dart`) gives the day
  they use. The pace marker jumps at each part's start to what is due by its
  end.
- The diary page shows the Activity missing-weight prompt below the weekly
  check-in, and only on today.
- `presentation/widgets/diary_day_type_labels.dart` gives the icon and the
  names of a day type. The Fortschritt tab uses them for its day rows.
- `presentation/diary_tab_change_flow.dart` (`diaryTabLeft`) is public UI
  for `features/home`: the home shell tells the diary when the user leaves
  its tab, and the diary selects today again (#753). A plan saved later in
  another tab still opens its day. After at least 5 minutes in the
  background, or on a new date, the diary page also returns to today; a
  shorter absence, such as a camera photo or a permission prompt, keeps the
  chosen day. A hidden diary pager jumps instead of sliding, since its muted
  ticker would hold the slide and undo a newer day later. When the earliest
  selectable day moves, for example when the plan loads after a cold start,
  the pager starts new pages on the selected day instead of jumping (#817).
- `presentation/widgets/diary_quick_eat_actions.dart`
  (`diaryQuickEatActions`) is public UI for `features/home`: the quick-eat
  actions for the selected day. The home shell shows them in its action panel
  when the "Essen" button of the bar is tapped. Its quick entry
  action opens `presentation/diary_quick_entry_page.dart`, which
  saves a calorie quick entry through the calories entry saver without an
  inventory item. Its "Planen" plans one day and meal only and stays disabled
  while the calories are empty.
- `presentation/progress_photo_capture_flow.dart`
  (`showProgressPhotoCapture`) is public UI for `features/home` and
  `features/progress`: the sheet
  that adds a progress photo for a pose and a day, from the camera or the
  gallery, and saves it through the Health progress photo repository. It
  takes a preset pose and day and returns whether a photo was saved. Diary
  owns it because the weekly check-in adds photos too: its photo step shows
  the first, a middle, and today's photo of a pose since the goal start.
  `presentation/widgets/progress_photo_frame.dart` (`ProgressPhotoFrame`) is
  public UI for `features/progress` too: one decrypted photo in a portrait
  frame. So is `progressPhotoPoseLabel` in
  `presentation/widgets/progress_photo_capture_sheet.dart`, the name of a
  pose.
- `presentation/widgets/diary_budget_card/diary_budget_line.dart`
  (`DiaryBudgetLine`) is public UI for `features/settings`: the eaten,
  planned and over parts of a budget line. The color editor of the design
  "Eigenes" draws its diary preview with it, so the preview bars look
  like the card's.
- `presentation/widgets/diary_budget_card/diary_budget_view_switch.dart`
  (`DiaryBudgetViewSwitch`, "Übrig | Gegessen") and
  `presentation/widgets/diary_budget_card/diary_budget_day_type_buttons.dart`
  (`DiaryBudgetDayTypeButtons`, training and pause) are public UI for
  `features/settings` too: plain widgets without controllers, which the
  same preview shows at the top of its budget card.
- `presentation/widgets/diary_meals_empty_state.dart` points to the "Essen"
  button on a day without logged food.
- `presentation/widgets/diary_burn_week_card/diary_balance_card.dart` loads
  the day's balance and macros and shows them in the budget card
  (`diary_budget_card/`), or the loading skeleton and the retry content.
- `presentation/diary_home_widget_summary_provider.dart`
  (`diaryHomeWidgetSummaryProvider`) with its value type
  `application/diary_home_widget_summary.dart` (`DiaryHomeWidgetSummary`) is
  a narrow, flat summary of today's dashboard built for
  `features/home_widget`. The provider sits in `presentation/` because it
  derives from the dashboard controller's state. It carries eaten
  and target kcal from the same daily metrics as the balance card, plus the
  macro bars. It hides the calorie-log and Burn Week internals
  `DiaryDayDashboardData` carries; `home_widget` reads only this provider,
  never the dashboard controller directly. It stays `null` until the data key
  is ready: the app starts the home widget sync during the splash, and
  without the key today's dashboard would load zeros and save them over the
  last good numbers. Once signed out it is all zeros, so the widget drops the
  last account's numbers.

Other features should compose the page or complete widgets instead of wiring
Diary application providers directly. `diaryHomeWidgetSummaryProvider` above
is the one accepted exception, for `features/home_widget`.

- `presentation/widgets/diary_weekly_checkin_sheet/` owns the weekly check-in
  as a tall bottom sheet in three steps: the review since the goal start with
  the measured TDEE and the goal it gives, the training days of
  the next run (Calories `TrainingDayChips` and `TrainingWeekDepotChart`), and
  the new targets. "Woche starten" saves the training days of the run, then
  applies the check-in, in one Calories controller action. A reached goal shows its own page and asks for
  a new goal. The sheet controller keeps the step and the choices while the
  data reloads. "Ziel ändern" closes the sheet for the Calories new-goal
  sheet; when that closes without a new goal, the section opens the check-in
  again and keeps the sheet controller alive in between, so the step and the
  choices stay.
- `presentation/widgets/diary_holo_preview_tile.dart`
  (`DiaryHoloPreviewTile`) is a debug entry for the Home side menu. It shows
  the budget card's gold foil without hitting the target
  (`DiaryHoloPreviewController`, off on every start).
- `presentation/widgets/diary_weekly_checkin_preview_tiles.dart`
  (`DiaryWeeklyCheckInPreviewTiles`) are debug entries for the Home side menu.
  They open the weekly check-in sheet for the latest completed window, or for
  demo data without one, and save nothing. The Home menu shows them in its
  collapsed debug section.

## Providers

- Application providers live in `application/`.
- Cache/data providers live in `data/`.
- Controllers live in `presentation/` next to the UI state they own.
- Diary does not use a feature-level `provider/` folder.
- Providers are generated with `@riverpod`; there are no new manual providers.

Main application adapters and mappers:

- `application/diary_day_dashboard_mappers.dart`
- `application/diary_balance_provider.dart`
- `application/diary_weekly_checkin_provider.dart` (diary rules over the
  calorie check-in data: reached goal, latest weight, missing weight)
- `application/diary_provider_warmup.dart`
- `application/diary_quick_eat_inventory_provider.dart`
- `presentation/diary_home_widget_summary_provider.dart` (public, read by
  `features/home_widget`)
- `application/diary_plan_start_day_provider.dart` (earliest selectable diary day)
- `application/diary_day_type_provider.dart` (training/normal/pause status and
  updates through the calorie goal controller)
- `data/diary_day_dashboard_cache_repository.dart`
- `presentation/controllers/diary_day_dashboard_controller.dart`
- `presentation/controllers/diary_balance_details_controller.dart` (quiet or
  detailed daily card; not saved, closed after a restart)
- `presentation/diary_calendar_controller.dart` (selected day and
  `diaryCalendarBoundsProvider`; range rules in `domain/diary_calendar_bounds.dart`)
- `application/diary_calendar_month_provider.dart` (what the calendar sheet in
  `presentation/widgets/diary_calendar_overview_sheet/` shows of a month: days
  on target against the budget with carryover, training and pause days, and
  the running section)

## Accepted Dependencies

- `core` for local day math, routes, theme tokens, and shared widgets.
- `features/activity` for the complete activity and weight diary section, the
  missing-weight prompt, and the Activity-owned weight tracking flow.
- `features/calories` for calorie log data, goal settings, Burn Week state, and
  the weekly check-in, read and changed through the calorie check-in
  providers and `CalorieWeeklyCheckInController`. The weekly
  check-in sheet opens the public new-goal sheet
  (`presentation/widgets/calorie_new_goal_flow.dart`) for "Ziel ändern" and
  when the active goal was reached. The entry details page saves its changes through
  the Calories `calorieEntrySaverProvider`.
- `features/health` for the connection status through
  `health_connection_actions.dart`.
- `features/inventory` for repository-backed quick-eat data, the public
  Inventory presentation flows used to complete inventory and manual-product
  entries, and the public eat page widgets of the entry details page and the
  nutrition table (`EatLabelTable`) of the meal page.
- `core/widgets` for optional shell chrome when the diary page is embedded.

Keep these dependencies at page, application adapter, or complete-section
boundaries. Do not make callers assemble another feature's internal widgets and
providers.

## Tests

- `test/features/diary/application/`
- `test/features/diary/presentation/`
