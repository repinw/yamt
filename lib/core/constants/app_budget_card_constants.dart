import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';

/// Sizes of the diary budget card: one big kcal number, thin lines and
/// grey surfaces with one accent.
abstract final class AppBudgetCard {
  /// Inner padding of the card.
  static const double padding = 18;

  /// Top padding of the card: the toggle row's 48 high tap areas put the
  /// visible buttons 14 below the card's edge, as in the mock.
  static const double topPadding = 14 - (AppSizes.minTapTarget - dayButton) / 2;

  /// Room between the bars and the card's lower edge with the details closed.
  /// The details button on the edge reaches into it.
  static const double closedBottomRoom = 30;

  /// Room between the last part of the card and its lower edge when that part
  /// can be tapped or read across the middle: the details button's tap area
  /// covers nothing of it.
  static const double openBottomRoom = AppSizes.minTapTarget;

  /// How far the details button reaches past the card's lower edge: at most
  /// the gap to the next tile, so it covers nothing of that tile.
  static const double detailsButtonOverhang = AppDashboard.gap;

  /// Width of the ring in the page's colour around the details button.
  static const double detailsButtonRing = 3;

  /// Size of the arrow in the details button.
  static const double detailsArrow = 20;

  /// Size of the calendar icon of "Nach Plan".
  static const double afterPlanIcon = 16;

  /// Gap between the words "Nach Plan" and the big number under them.
  static const double afterPlanGap = 12;

  /// Gap between the sections of the card.
  static const double sectionGap = 16;

  /// Gap between the toggle row and the body under it. The row's 48 high tap
  /// areas already leave part of the visible gap, so the buttons stand
  /// [macroGap] above the macro column, as far as two macro rows stand apart.
  static const double toggleRowGap =
      macroGap - (AppSizes.minTapTarget - dayButton) / 2;

  /// Largest font size of the kcal number; longer numbers shrink to fit
  /// their column.
  static const double bigNumber = 64;

  /// Share of its column that a shrunk big number takes, so that rounding
  /// never pushes it out of the column.
  static const double fitMargin = 0.995;

  /// Most times that a big number is measured and shrunk again until it
  /// fits its column.
  static const int fitSteps = 6;

  /// Font size of a word in place of the kcal number, such as "Pausentag".
  static const double bigWord = 38;

  /// Letter spacing of the kcal number, as a share of its font size.
  static const double bigNumberTracking = -0.045;

  /// Line height of the kcal number.
  static const double bigNumberLineHeight = 0.9;

  /// Font size of the grams left of a macro.
  static const double macroValue = 23;

  /// Gap between the kcal column and the macro column.
  static const double columnGap = 20;

  /// Share of the width that the kcal column takes next to the macros.
  static const int kcalColumnFlex = 11;

  /// Share of the width that the macro column takes next to the kcal number.
  static const int macroColumnFlex = 10;

  /// Gap between two macro rows.
  static const double macroGap = 8;

  /// Height of the kcal line, the goal marker included.
  static const double line = 23.7;

  /// Height of the bar inside the kcal line.
  static const double lineBar = 10.1;

  /// Height of a macro line, the goal marker included.
  static const double macroLine = 16.9;

  /// Height of the bar inside a macro line.
  static const double macroLineBar = 6.8;

  /// How much further the kcal bar's lower edge stands from the end of its
  /// line than the macro bar's does. The budget card cuts this off the kcal
  /// line, so that the room under the kcal bar is that under a macro bar.
  static const double kcalLineLift =
      (line - lineBar) / 2 - (macroLine - macroLineBar) / 2;

  /// How much of the kcal line's height lies under its bar. The budget card
  /// cuts this off the kcal line where no text follows, so that the block of
  /// the kcal column ends where the bar does.
  static const double kcalLineBelowBar = (line - lineBar) / 2;

  /// Width of the goal marker of the kcal line.
  static const double goalMarker = 3;

  /// Width of the goal marker of a macro line.
  static const double macroGoalMarker = 2;

  /// The lines reach this share of the goal, so the overage stays visible.
  static const double lineScale = 1.2;

  /// Width of the pace marker's triangle above the kcal line.
  static const double paceMarker = 9;

  /// Width of the pace marker's stroke through the kcal line.
  static const double paceStroke = 1.5;

  /// Gap between the blocks of the parts of the day.
  static const double mealBlockGap = 4;

  /// Height of the blocks of the parts of the day.
  static const double mealSharesBar = 16;

  /// Size of a border handle of the parts of the day.
  static const double mealSharesHandle = 28;

  /// Height of a toggle chip.
  static const double chip = 34;

  /// Height of the track of the "Übrig | Gegessen" switch.
  static const double viewSwitch = 36;

  /// Gap between the track of the view switch and its pressed segment.
  static const double viewSwitchInset = 2;

  /// Line width of a toggle chip that is off.
  static const double chipOutline = 1.5;

  /// Check icon of a toggle chip that is on.
  static const double chipIcon = 15;

  /// Padding of the card: the toggle row's last tap area reaches into the end
  /// padding.
  static const EdgeInsetsDirectional cardInsets =
      EdgeInsetsDirectional.fromSTEB(
        padding,
        topPadding,
        padding - dayTypeHitOverhang,
        0,
      );

  /// Padding of the content without a card: it uses the whole width, the toggle
  /// row's tap area reaches past the tile's edge (see DiaryBudgetEndBleed).
  static const EdgeInsetsDirectional bareInsets = EdgeInsetsDirectional.only(
    top: topPadding,
  );

  /// Edge length of a day type button and of the details button.
  static const double dayButton = 36;

  /// Visible gap between the training and the pause button.
  static const double dayTypeGap = 4;

  /// How far the tap area of a day type button reaches past its outer side,
  /// so each button takes a 48 wide tap with only [dayTypeGap] between them.
  static const double dayTypeHitOverhang =
      AppSizes.minTapTarget - dayButton - dayTypeGap / 2;

  /// Smallest gap between the view switch and the day type buttons, so that
  /// a word springing open has room.
  static const double toggleRowSlack = 8;

  /// Icon inside a day type button.
  static const double dayIcon = 18;

  /// How long a part of the details takes to fade in.
  static const Duration fadeIn = Duration(milliseconds: 260);

  /// Scale of a button while it is pressed.
  static const double pressScale = 0.96;

  /// How much later each lower part of the details starts to fade in.
  static const Duration fadeInStagger = Duration(milliseconds: 40);

  /// How far a part of the details slides down while it fades in.
  static const double fadeInOffset = 6;

  /// Height of one ledger row.
  static const double ledgerRow = 26;

  /// Largest share of a ledger row that a value takes at large text; the
  /// value shrinks beyond it and the label wraps in the rest.
  static const double ledgerValueMaxShare = 0.5;

  /// Edge length of a day in the week strip.
  static const double weekDay = 32;

  /// Gap between two days in the week strip.
  static const double weekDayGap = 4;

  /// Width of the ring of a day in the week strip.
  static const double weekDayRing = 2;
}
