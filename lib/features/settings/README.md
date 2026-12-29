# Settings Feature

Settings owns user preference and account surfaces. It composes finished
feature-owned controls for account, health, calories, appearance, and app
settings.

## Owns

- Settings and account pages under `presentation/pages/`, and the profile
  page `presentation/profile_page.dart`.
- Settings tiles, account cards, the profile page sections, and account
  dialogs under `presentation/widgets/<widget_name>/`.
- Account page flow and account controller state under `presentation/controllers/`.
- The account's choice "Icons für Artikel ohne Bild" in Personalisierung: its
  row `presentation/widgets/settings_item_icon_requests_tile.dart`, its
  controller, and the repository that keeps it with the account.
  `lib/app.dart` follows the controller and lets item names go out for icons
  only while it is on.

## Does Not Own

- Authentication infrastructure or Google sign-in controller behavior.
- Health Connect infrastructure, platform permissions, or health data.
- Calorie goal calculation, calorie state refresh, or calorie trend state.
- Home shell navigation state.
- Asking for icons (core `ItemIcons`); Settings owns only the choice.

## Public Edge

- `presentation/pages/settings_page.dart` is the main settings page. It is a
  pushed page with its own app bar, opened from the home side menu at
  `AppRoutes.homeSettings`, or at `AppRoutes.homeSettingsAppearance`, which
  opens it scrolled to the Appearance section.
- `presentation/pages/account_page.dart` is the account management page.
- `presentation/settings_custom_colors_page.dart` is the color editor of
  the design "Individuell" at `AppRoutes.homeSettingsCustomColors`, opened
  from the Appearance section. The section's design row picks System, Light,
  Dark or Custom (`settings_design_flow.dart`); the first switch to Custom
  asks whether the colors start as a copy of Light or Dark. The colors and
  the design live in `lib/core/theme/` (`AppCustomColorsController`,
  `AppDesignController`); the editor draws its preview with the diary's
  `DiaryBudgetLine`, `DiaryBudgetViewSwitch` and `DiaryBudgetDayTypeButtons`.
- `presentation/settings_sources_page.dart` is the static page "Quellen" that
  names the sources and licences of our product data. It is at
  `AppRoutes.homeSettingsSources`, opened from the row "Quellen" directly
  above "Über die App". It has no provider. Criteria: `CRITERIA.md`.
- `presentation/widgets/settings_link_tile.dart` is a row that opens an address
  in the browser: every row of "Quellen", and the row "Datenschutz", whose
  address per language is the text `settingsPrivacyUrl`.
- `presentation/profile_page.dart` is the profile page. It is a pushed page
  with its own app bar, opened from the Home side menu at
  `AppRoutes.homeProfile`. It shows who the user is, the weight (trend
  weight, last weigh-in, start weight, weekly trend, a 14-day chart, and a
  weigh-in button), and the body data as tiles. The current goal is on the
  Fortschritt tab.
  Height, birthday, and sex tiles, and the start weight until a TDEE is
  learned, open `ProfileBodyEditSheet`. The sheet shows what the edit changes
  on today's calorie goal and macros before "Apply" saves it
  (`ProfileBodyEditController`, calories `CalorieBodyEditService`). The
  training tile shows the training days of the current 7-day run and opens
  `ProfileTrainingEditSheet`, which sets them for this run only
  (`ProfileTrainingEditController`, calories `CalorieRunTrainingService`).
- `presentation/widgets/settings_health_connect_tile/settings_health_connect_tile.dart` is the settings-owned tile that
  delegates Health connection actions to the Health feature. A device that
  cannot use Health Connect gets this row at the bottom of its section, not
  at the top.
- `presentation/widgets/settings_steps_tile.dart` is the switch for the steps
  in the diary. Turning it on connects Health when needed. Health owns the
  choice.
- `presentation/widgets/settings_week_balance_tile.dart` is the row next to
  the steps switch. It shows the mode as its subtitle, and a tap opens the
  Calories menu `showWeekBalanceMenu`. Calories owns the menu and the choice.
- Reusable settings tile components under `presentation/widgets/settings_tiles/`.
  `SettingsSection` works without a title; titles and subtitles of
  `SettingsTile` wrap, and a row with an `onTap` is at least 48 high.

Other features should compose the page or complete settings widgets instead of
wiring Settings provider internals directly.

## Providers

- Providers use Riverpod code generation.

Current providers:

- `data/secondary_auth_client.dart`
- `presentation/controllers/account_controller.dart`
- `presentation/controllers/account_link_conflict_controller.dart`
- `presentation/controllers/account_page_flow_service.dart`

## Accepted Dependencies

- `core` for routes, theme controllers, app version, shared layout, and common
  widgets.
- `features/activity` for the weigh-in dialog of the profile page
  (`DiaryWeightTrackingFlow`).
- `features/auth` for account data, auth actions, and auth error mapping.
- `features/calories` for the profile page's body data and macro weight
  (settings repository and nutrition target resolver), calorie goal
  settings surfaces, and the week balance menu (`showWeekBalanceMenu`).
- `features/diary` for `DiaryBudgetLine`, `DiaryBudgetViewSwitch` and
  `DiaryBudgetDayTypeButtons` in the color editor's preview.
- `features/health` for Health connection status, actions, domain result
  models, and the recent weights of the profile page.
- `features/home_widget` for the home-screen widget's silent/verbose choice,
  rendered in the App section through its public
  `HomeWidgetVerboseModeBuilder`.
- `features/inventory` for the day-before reminder's switch and time and the
  rest question's switch (kept with the account, not the device). The day-before reminder renders in the App section, the rest question in the Personalisierung group, through their public
  `PlanShortageReminderSettingsBuilder` and `RestToStockQuestionSettingsBuilder`.
- `core/widgets` for shared layout helpers.
- `features/shared` for shared credential form widgets.

Keep cross-feature work at page, tile, or application action boundaries. Do not
make Settings own calorie or health business rules.

## Tests

- `test/features/settings/`
