/// Shared fixed dimensions used by widgets.
abstract final class AppSizes {
  /// Default icon size.
  static const double iconSmall = 20;

  /// Large icon size, such as a leading icon of a row.
  static const double iconMedium = 24;

  /// Width to height of a progress photo, portrait 3:4.
  static const double progressPhotoAspectRatio = 3 / 4;

  /// Size of icon container in dialogs.
  static const double dialogIconContainer = 44;

  /// Edge length of the picture of the product assigned to a receipt line.
  static const double matchedProductThumbnail = 44;

  /// Width of action chevrons.
  static const double actionChevron = 14;

  /// Size of welcome screen icon.
  static const double welcomeIcon = 80;

  /// Size of inline progress indicators.
  static const double inlineProgressIndicator = 20;

  /// Size of the spinner in the blocking progress box.
  static const double progressBoxSpinner = 32;

  /// Stroke width for progress indicators.
  static const double progressStrokeWidth = 2;

  /// Height of captured-image scan previews.
  static const double scanPreviewHeight = 220;

  /// Height of animated scan lines.
  static const double scanLineHeight = 3;

  /// Standard one-physical-line divider height.
  static const double dividerThickness = 1;

  /// Icon size in the home bottom navigation.
  static const double homeBottomNavIcon = 20;

  /// Icon size in snack bars.
  static const double snackBarIcon = 20;

  /// Icon size in the offline strip under the status bar.
  static const double offlineBannerIcon = 16;

  /// Elevation of a snack bar over the page.
  static const double snackBarElevation = 6;

  /// How far a hidden snack bar sits above its place, in card heights.
  static const double snackBarHiddenSlide = -1.5;

  /// Width of the handle that shows a snack bar can be swiped up.
  static const double snackBarHandleWidth = 32;

  /// Height of the snack bar handle.
  static const double snackBarHandleHeight = 4;

  /// Width of the handle at the top of a bottom sheet.
  static const double sheetHandleWidth = 32;

  /// Height of the handle at the top of a bottom sheet.
  static const double sheetHandleHeight = 4;

  /// Diameter of the avatar on the settings profile card.
  static const double settingsAvatar = 52;

  /// Diameter of the color swatch in a settings row value.
  static const double settingsSwatch = 12;

  /// Max width for settings-style content columns.
  static const double narrowContentMaxWidth = 560;

  /// Border width that separates a count badge from the image below it.
  static const double badgeBorderWidth = 2;

  /// Border width that marks the picked one of several choice tiles.
  static const double selectedBorder = 2;

  /// Minimum size of a tap target.
  static const double minTapTarget = 48;

  /// Largest edge of a tile in the grid of drawn icons to choose from.
  static const double iconChoiceTile = 68;

  /// Edge of the picture in the header of that grid.
  static const double iconChoiceHeader = 64;

  /// Height of a full-width primary action button.
  static const double primaryActionHeight = 56;

  /// Width of the drawn barcode icon when no icon size is set.
  static const double barcodeIcon = 20;

  /// Height of the drawn barcode icon relative to its width.
  static const double barcodeIconAspect = 0.75;

  /// Size of the speech bubble in the KI icon relative to the icon.
  static const double kiIconBubbleScale = 0.8;

  /// Size of the camera badge in the KI icon relative to the icon.
  static const double kiIconBadgeScale = 0.55;

  /// Gap cut out of the bubble around the camera badge, relative to the icon.
  static const double kiIconBadgeGapScale = 0.05;

  /// Height for compact search fields and adjacent square controls.
  static const double compactSearchControlHeight = 52;

  /// Width reserved for compact search leading icon.
  static const double compactSearchPrefixWidth = 42;

  /// Size for compact search inline icon buttons.
  static const double compactSearchInlineAction = 40;

  /// Icon size for compact search controls.
  static const double compactSearchIcon = 18;

  /// Width of a text field that sits inline between chips.
  static const double inlineChipInputWidth = 160;

  /// Icon size of a leading icon in a setup row; the row text starts after
  /// it.
  static const double setupRowIcon = 24;

  /// Icon size for compact search settings button.
  static const double compactSearchSettingsIcon = 21;

  /// Size of small progress spinners, such as in search fields and tiles.
  static const double smallProgressIndicator = 16;

  /// Icon size for segmented controls.
  static const double segmentedControlIcon = 16;

  /// Top gap above compact metric values.
  static const double compactMetricValueTopGap = 6;

  /// Font size for compact metric labels.
  static const double compactMetricLabelFont = 12;

  /// Font size for compact metric values.
  static const double compactMetricValueFont = 16;

  /// Reserved height for compact metric values.
  static const double compactMetricValueSlotHeight = 24;

  /// Divider width for compact metric cards.
  static const double compactMetricDividerWidth = 1;

  /// Vertical divider height for compact metric cards.
  static const double compactMetricDividerHeight = 38;

  /// Skeleton value width for compact metric cards.
  static const double compactMetricSkeletonValueWidth = 58;

  /// Skeleton value height for compact metric cards.
  static const double compactMetricSkeletonValueHeight = 18;

  /// Line width of the trend weight in the weight chart.
  static const double weightChartTrendLineWidth = 3;

  /// Dot radius of a measured weigh-in in the weight chart.
  static const double weightChartScaleDotRadius = 2.5;

  /// Icon inside an icon badge.
  static const double iconBadgeIcon = 18;

  /// Edge length of the household invite QR code.
  static const double householdInviteQrCode = 200;

  /// Edge length of the scan window for QR codes.
  static const double qrScanWindow = 240;

  /// Most product images in a collage of several foods.
  static const int collageImages = 4;

  /// Thickness of a thin divider line.
  static const double hairline = 1;

  /// Edge length of the tilted initial tile on the profile and in the menu.
  static const double profileInitialTile = 44;

  /// Edge length of the icon tile of a side menu entry.
  static const double homeMenuIconTile = 34;

  /// Icon inside a side menu icon tile.
  static const double homeMenuIcon = 18;

  /// Height of the recent weight chart on the profile.
  static const double profileWeightChart = 64;

  /// Smallest weight range in kg the profile chart spans, so small swings
  /// do not look steep.
  static const double profileWeightChartMinRangeKg = 1;

  /// Edge length of a macro color square on the profile.
  static const double profileMacroSquare = 8;

  /// Scale of the home page while the side menu is open.
  static const double homeSlideMenuPageScale = 0.7;

  /// Left edge of the scaled home page, as a share of the screen width.
  static const double homeSlideMenuPageLeft = 0.66;

  /// Top edge of the scaled home page, as a share of the screen height.
  static const double homeSlideMenuPageTop = 0.15;

  /// Scale of the faded card behind the home page.
  static const double homeSlideMenuGhostScale = 0.62;

  /// Left edge of the faded card, as a share of the screen width.
  static const double homeSlideMenuGhostLeft = 0.615;

  /// Top edge of the faded card, as a share of the screen height.
  static const double homeSlideMenuGhostTop = 0.2;

  /// Width of the side menu entries, as a share of the screen width.
  static const double homeSlideMenuContentWidth = 0.62;

  /// Share of the width that the action panel on the right uses; narrower
  /// than the side menu, so its icons clear the shadow of the slid page.
  static const double homeActionPanelContentWidth = 0.54;

  /// Corner radius of the scaled home page, before scaling.
  static const double homeSlideMenuPageRadius = 36;

  /// Tap area of a labeled header tool.
  static const double headerTool = 56;

  /// Height of the header of a home tab at normal text: one row of
  /// [headerTool] with 6 above and below. The menu button of every tab sits
  /// at the same place because every header has this height.
  static const double homeHeader = 68;

  /// Icon or emoji of a labeled header tool.
  static const double headerToolSymbol = 20;

  /// Gap between the symbol and the word of a labeled header tool.
  static const double headerToolGap = 4;

  /// Height of a gradient track of the color picker.
  static const double colorPickerTrack = 28;

  /// Diameter of the wheel in the color panel of the design "Individuell",
  /// small enough to leave the preview in view.
  static const double customColorWheel = 168;

  /// Diameter of the marker on the color wheel.
  static const double colorWheelMarker = 24;

  /// Width of the white ring around that marker.
  static const double colorWheelMarkerRing = 3;

  /// Diameter of a swatch in the color strip of the design "Individuell".
  static const double customColorSwatch = 36;

  /// Width of one swatch with its name in that strip.
  static const double customColorChipWidth = 64;

  /// Diameter of a color dot in the sample of a design.
  static const double customColorDot = 14;

  /// Largest width of the pot chip of a line on "Portion".
  static const double kochmodusPotChipMaxWidth = 200;

  /// Height of the thin line between two columns of a macro line.
  static const double macroSeparatorHeight = 12;

  /// Largest text scale of a macro line of a diary row. Above it the line
  /// stops growing, so the columns of the rows stay at the same place. It is
  /// the largest scale at which the line (about 142 dp) still fits the name
  /// column of a plan with its check button on a 360 dp wide phone.
  static const double macroLineMaxTextScale = 1;

  /// Icon size of the small arrow after the name of a row that opens.
  static const double rowOpenArrow = 18;

  /// Width that the name column of a food row keeps at least at the normal
  /// text size, beside the kcal and the amount. It grows with the text size;
  /// where it does not fit, the kcal and the amount move under the name.
  static const double foodRowNameMinWidth = 48;

  /// Each side of the square for the photo in the utensil sheet.
  static const double utensilPhotoSquare = 134;

  /// The pot icon that stands in for a utensil photo.
  static const double utensilPotIcon = 48;

  /// The mark on a utensil tile that shows whether it is chosen.
  static const double utensilChoiceMark = 28;

  /// Largest text scale at which the photo and the two buttons of the utensil
  /// sheet stand side by side; above it they stack, so their words stay whole.
  static const double utensilSheetSideBySideMaxTextScale = 1.3;

  /// Largest text scale of a worded app bar action; the app bar title stops
  /// growing there too.
  static const double appBarActionMaxTextScale = 1.34;
}
