import 'package:meta/meta.dart';

/// A size a diary dashboard tile can take, in grid cells.
enum DiaryTileSize {
  /// One cell.
  s1x1(1, 1),

  /// Two cells side by side.
  s2x1(2, 1),

  /// Two by two cells.
  s2x2(2, 2),

  /// One full-width row.
  s4x1(4, 1),

  /// Two full-width rows.
  s4x2(4, 2),

  /// The full width at the height its content needs, such as the budget
  /// card.
  wide(4, null);

  new(this.columns, this.rows);

  /// Columns the tile spans.
  final int columns;

  /// Rows the tile spans, or null when its content sets the height.
  final int? rows;

  /// Whether the content sets the height.
  bool get isWide => rows == null;
}

/// What the dashboard needs to know of one tile kind to resolve a layout.
@immutable
class DiaryTileSpec {
  /// Creates the spec of tile [id].
  const new({
    required this.id,
    required this.sizes,
    required this.defaultSize,
    required this.modes,
    this.visibleByDefault = true,
  });

  /// Stable id, saved in the layout.
  final String id;

  /// Sizes the tile offers, smallest first.
  final List<DiaryTileSize> sizes;

  /// Size of a newly shown tile.
  final DiaryTileSize defaultSize;

  /// Ids of the display modes the tile offers; the first is the default.
  final List<String> modes;

  /// Whether the default layout shows the tile. Others start hidden.
  final bool visibleByDefault;

  /// Mode of a newly shown tile.
  String get defaultMode => modes.first;
}

/// Ids of the diary dashboard tiles, saved in the layout.
abstract final class DiaryTileIds {
  /// The budget card.
  static const budget = 'budget';

  /// Calories eaten against the day's goal.
  static const kcal = 'kcal';

  /// Protein, carbs and fat against their goals.
  static const macros = 'macros';

  /// The weight trend.
  static const weight = 'weight';

  /// The daily energy expenditure the app learned.
  static const tdee = 'tdee';

  /// Training, normal or pause day.
  static const dayType = 'daytype';

  /// Calories per meal.
  static const meals = 'meals';

  /// Past days with plans that were never eaten.
  static const overdue = 'overdue';

  /// The week of the goal run as a strip of days.
  static const week = 'week';

  /// The steps of the day.
  static const steps = 'steps';

  /// The foods of the day, grouped by meal.
  static const entries = 'entries';
}

/// Ids of the display modes of the diary dashboard tiles, saved in the
/// layout. Tiles that show the same kind of view share an id.
abstract final class DiaryTileModes {
  /// The budget card as it is.
  static const card = 'card';

  /// One number.
  static const number = 'number';

  /// A number per value.
  static const numbers = 'numbers';

  /// One progress bar.
  static const bar = 'bar';

  /// A bar per value.
  static const bars = 'bars';

  /// One progress ring.
  static const ring = 'ring';

  /// A progress ring per value.
  static const rings = 'rings';

  /// The last values as a line.
  static const sparkline = 'sparkline';

  /// The value next to the goal it is compared with.
  static const compare = 'compare';

  /// An icon for the value.
  static const icon = 'icon';

  /// Buttons that switch the value.
  static const toggle = 'toggle';

  /// One line per item.
  static const list = 'list';

  /// How many there are.
  static const count = 'count';

  /// The weekdays.
  static const days = 'days';

  /// The food list with pictures; shown in the view choice, not yet
  /// selectable.
  static const pictures = 'pictures';

  /// The food list as a table; shown in the view choice, not yet
  /// selectable.
  static const table = 'table';
}

/// Every tile the diary dashboard offers, in the order of the default
/// layout. A tile added later sorts itself in after the tile before it here.
const diaryDashboardTileSpecs = <DiaryTileSpec>[
  diaryBudgetTileSpec,
  diaryWeekTileSpec,
  diaryStepsTileSpec,
  diaryKcalTileSpec,
  diaryMacrosTileSpec,
  diaryWeightTileSpec,
  diaryTdeeTileSpec,
  diaryDayTypeTileSpec,
  diaryMealsTileSpec,
  diaryOverdueTileSpec,
  diaryEntriesTileSpec,
];

/// The budget card, as one wide tile.
const diaryBudgetTileSpec = DiaryTileSpec(
  id: DiaryTileIds.budget,
  sizes: [DiaryTileSize.wide],
  defaultSize: DiaryTileSize.wide,
  modes: [DiaryTileModes.card],
);

/// The week card, as one wide tile.
const diaryWeekTileSpec = DiaryTileSpec(
  id: DiaryTileIds.week,
  sizes: [DiaryTileSize.s4x1],
  defaultSize: DiaryTileSize.s4x1,
  modes: [DiaryTileModes.card],
);

/// The steps card, as one wide tile.
const diaryStepsTileSpec = DiaryTileSpec(
  id: DiaryTileIds.steps,
  sizes: [DiaryTileSize.s4x1],
  defaultSize: DiaryTileSize.s4x1,
  modes: [DiaryTileModes.card],
);

/// Calories left or eaten of the day.
const diaryKcalTileSpec = DiaryTileSpec(
  id: DiaryTileIds.kcal,
  sizes: [
    DiaryTileSize.s1x1,
    DiaryTileSize.s2x1,
    DiaryTileSize.s2x2,
    DiaryTileSize.s4x1,
  ],
  defaultSize: DiaryTileSize.s2x1,
  modes: [DiaryTileModes.number, DiaryTileModes.bar, DiaryTileModes.ring],
  visibleByDefault: false,
);

/// Protein, carbs and fat of the day.
const diaryMacrosTileSpec = DiaryTileSpec(
  id: DiaryTileIds.macros,
  sizes: [
    DiaryTileSize.s2x1,
    DiaryTileSize.s2x2,
    DiaryTileSize.s4x1,
    DiaryTileSize.s4x2,
  ],
  defaultSize: DiaryTileSize.s4x1,
  modes: [DiaryTileModes.bars, DiaryTileModes.rings, DiaryTileModes.numbers],
  visibleByDefault: false,
);

/// The weight trend up to the day.
const diaryWeightTileSpec = DiaryTileSpec(
  id: DiaryTileIds.weight,
  sizes: [
    DiaryTileSize.s1x1,
    DiaryTileSize.s2x1,
    DiaryTileSize.s2x2,
    DiaryTileSize.s4x1,
  ],
  defaultSize: DiaryTileSize.s2x1,
  modes: [DiaryTileModes.number, DiaryTileModes.sparkline],
  visibleByDefault: false,
);

/// The daily energy expenditure the app learned.
const diaryTdeeTileSpec = DiaryTileSpec(
  id: DiaryTileIds.tdee,
  sizes: [DiaryTileSize.s1x1, DiaryTileSize.s2x1, DiaryTileSize.s4x1],
  defaultSize: DiaryTileSize.s2x1,
  modes: [DiaryTileModes.number, DiaryTileModes.compare],
  visibleByDefault: false,
);

/// Training, normal or pause day.
const diaryDayTypeTileSpec = DiaryTileSpec(
  id: DiaryTileIds.dayType,
  sizes: [DiaryTileSize.s1x1, DiaryTileSize.s2x1],
  defaultSize: DiaryTileSize.s2x1,
  modes: [DiaryTileModes.icon, DiaryTileModes.toggle],
  visibleByDefault: false,
);

/// Calories per meal of the day.
const diaryMealsTileSpec = DiaryTileSpec(
  id: DiaryTileIds.meals,
  sizes: [
    DiaryTileSize.s2x1,
    DiaryTileSize.s2x2,
    DiaryTileSize.s4x1,
    DiaryTileSize.s4x2,
  ],
  defaultSize: DiaryTileSize.s4x1,
  modes: [DiaryTileModes.bars, DiaryTileModes.list],
  visibleByDefault: false,
);

/// Past days with plans that were never eaten.
const diaryOverdueTileSpec = DiaryTileSpec(
  id: DiaryTileIds.overdue,
  sizes: [DiaryTileSize.s1x1, DiaryTileSize.s2x1, DiaryTileSize.s4x1],
  defaultSize: DiaryTileSize.s2x1,
  modes: [DiaryTileModes.count, DiaryTileModes.days],
  visibleByDefault: false,
);

/// The foods of the day, as one wide tile. "Balken" comes first, so it is
/// the view of a new install and also the one a layout saved with the old
/// single view ("card") resolves to (#1015).
const diaryEntriesTileSpec = DiaryTileSpec(
  id: DiaryTileIds.entries,
  sizes: [DiaryTileSize.wide],
  defaultSize: DiaryTileSize.wide,
  modes: [DiaryTileModes.bars, DiaryTileModes.list],
);
