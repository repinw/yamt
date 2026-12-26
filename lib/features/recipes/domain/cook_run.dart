import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:yamt/core/domain/date_time_json_converter.dart';
import 'package:yamt/features/recipes/domain/cook_run_contents.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

part 'cook_run.g.dart';

/// What a cook run cooks.
enum CookRunKind {
  /// A recipe of the Kochbuch.
  recipe,

  /// Free cooking without a recipe.
  free,
}

/// The step a cook run is on. A finished or discarded run is deleted, so it
/// has no step.
enum CookRunStep {
  /// Choosing the pots.
  pots,

  /// Assigning the lines to the Vorrat ("Zuweisen").
  assign,

  /// Waiting for the shopping.
  paused,

  /// Cooking.
  cook,

  /// Splitting into meals.
  portion,
}

/// One cooking ("Kochvorgang") of the household. Everyone in the household
/// can go on with it, portion it or discard it. Its takes reserve Vorrat
/// items until it ends.
///
/// [versionId], [notWeighed], [swaps] and [originals] are not part of the
/// JSON: app 3.11.1 refuses a cooking whose JSON has a key it does not know.
/// The repository stores them next to the encrypted payload.
@immutable
@JsonSerializable(
  fieldRename: FieldRename.snake,
  explicitToJson: true,
  disallowUnrecognizedKeys: true,
)
class CookRun with CookRunContents {
  /// Creates a cook run. It keeps of [notWeighed] what [cookNotWeighed] allows
  /// ([notWeighedByText] without it), of [swaps] and [originals] the lines'.
  /// Throws an [ArgumentError] for [basePortions] or [portions] below 1.
  new({
    required this.id,
    required this.kind,
    required this.step,
    required this.recipeId,
    required this.name,
    required this.imageAssetId,
    required this.imageUrl,
    required this.basePortions,
    required this.portions,
    required this.steps,
    required this.startedBy,
    required this.startedByName,
    required this.startedAt,
    required this.lines,
    required this.pots,
    required this.withGuide,
    required this.guideStep,
    required this.timers,
    required this.meals,
    required this.toCookbook,
    required this.droppedItemIds,
    this.versionId,
    Set<String>? notWeighed,
    Map<String, String> swaps = const {},
    Map<String, String?> originals = const {},
  }) : notWeighed = cookNotWeighed(lines, notWeighed),
       swaps = cookOfLines(lines, swaps),
       originals = cookOfLines(lines, originals) {
    if (basePortions < 1 || portions < 1) {
      throw ArgumentError('Cook run $id needs portions of at least 1.');
    }
  }

  /// Reads a cook run.
  factory fromJson(Map<String, dynamic> json) => _$CookRunFromJson(json);

  /// `recipe-<templateId>` for a recipe, a uuid for free cooking.
  @JsonKey(required: true)
  final String id;

  /// What the run cooks.
  @JsonKey(required: true)
  final CookRunKind kind;

  /// The step the run is on.
  @JsonKey(required: true)
  final CookRunStep step;

  /// The recipe template, `null` for free cooking.
  @JsonKey(required: true)
  final String? recipeId;

  /// The recipe's name, or the name of free cooking.
  @JsonKey(required: true)
  final String name;

  /// The recipe's image asset.
  @JsonKey(required: true)
  final String? imageAssetId;

  /// The recipe's image address.
  @JsonKey(required: true)
  final String? imageUrl;

  /// The portions the recipe is written for; 1 for free cooking.
  @JsonKey(required: true)
  final int basePortions;

  /// The portions this cooking makes.
  @JsonKey(required: true)
  final int portions;

  /// The recipe's instructions, empty for free cooking.
  @JsonKey(required: true)
  final List<String> steps;

  /// The uid of the member who started the run.
  @JsonKey(required: true)
  final String startedBy;

  /// That member's name when the run started.
  @JsonKey(required: true)
  final String startedByName;

  /// When the run started.
  @JsonKey(required: true)
  @DateTimeJsonConverter()
  final DateTime startedAt;

  @override
  @JsonKey(required: true)
  final List<CookRunLine> lines;

  /// What the run cooks in, `null` until the cook chose.
  @JsonKey(required: true)
  final CookPotChoice? pots;

  /// Whether the cook follows the guide ("Kochhelfer").
  @JsonKey(required: true)
  final bool withGuide;

  /// The instruction the guide shows.
  @JsonKey(required: true)
  final int guideStep;

  /// The running timers.
  @JsonKey(required: true)
  final List<CookTimer> timers;

  /// The meals typed in while portioning, one per pot.
  @JsonKey(required: true)
  final List<CookMealDraft> meals;

  /// Whether free cooking ends with a new Kochbuch recipe.
  @JsonKey(required: true)
  final bool toCookbook;

  /// Items that search, barcode or AI put into the Vorrat for lines the
  /// cook removed since; they count like [CookRunLine.addedItemIds].
  @override
  @JsonKey(required: true)
  final List<String> droppedItemIds;

  /// The Fassung of the recipe the cooking started with: a version's id or
  /// 'last-cook', `null` for the Original. It never changes.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? versionId;

  /// The "nicht gewogen" lines ("Nicht wiegen"), waiting for their estimate
  /// or taking their estimate or kept food ([cookNotWeighed]).
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Set<String> notWeighed;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Map<String, String> swaps;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Map<String, String?> originals;

  /// The stored form.
  Map<String, dynamic> toJson() => _$CookRunToJson(this);

  /// A copy with the given fields replaced.
  CookRun copyWith({
    CookRunStep? step,
    int? portions,
    List<CookRunLine>? lines,
    CookPotChoice? pots,
    bool? withGuide,
    int? guideStep,
    List<CookTimer>? timers,
    List<CookMealDraft>? meals,
    bool? toCookbook,
    List<String>? droppedItemIds,
    Set<String>? notWeighed,
    Map<String, String>? swaps,
  }) => CookRun(
    id: id,
    kind: kind,
    step: step ?? this.step,
    recipeId: recipeId,
    name: name,
    imageAssetId: imageAssetId,
    imageUrl: imageUrl,
    basePortions: basePortions,
    portions: portions ?? this.portions,
    steps: steps,
    startedBy: startedBy,
    startedByName: startedByName,
    startedAt: startedAt,
    lines: lines ?? this.lines,
    pots: pots ?? this.pots,
    withGuide: withGuide ?? this.withGuide,
    guideStep: guideStep ?? this.guideStep,
    timers: timers ?? this.timers,
    meals: meals ?? this.meals,
    toCookbook: toCookbook ?? this.toCookbook,
    droppedItemIds: droppedItemIds ?? this.droppedItemIds,
    versionId: versionId,
    notWeighed: notWeighed ?? this.notWeighed,
    swaps: swaps ?? this.swaps,
    originals: originals,
  );

  /// The id of this one cooking. [id] comes back with every cooking of a
  /// recipe; [startedAt] tells them apart and stays the same on a retry.
  String get cookingId => '$id-${startedAt.millisecondsSinceEpoch}';

  /// Whether the cook still assigns before cooking ("Zutaten zuordnen"):
  /// [hasLineToAssign]; free cooking never assigns.
  bool get needsAssigning => kind == CookRunKind.recipe && hasLineToAssign;

  List<Object?> get _props => [
    id,
    kind,
    step,
    recipeId,
    name,
    imageAssetId,
    imageUrl,
    basePortions,
    portions,
    steps,
    startedBy,
    startedByName,
    startedAt,
    lines,
    pots,
    withGuide,
    guideStep,
    timers,
    meals,
    toCookbook,
    droppedItemIds,
    versionId,
    notWeighed,
    swaps,
    originals,
  ];

  @override
  bool operator ==(Object other) =>
      other is CookRun &&
      const DeepCollectionEquality().equals(other._props, _props);

  @override
  int get hashCode => const DeepCollectionEquality().hash(_props);
}

/// What all [runs] together take from each item, by item id.
Map<String, int> reservationsOf(Iterable<CookRun> runs) {
  final sums = <String, int>{};
  for (final run in runs) {
    for (final MapEntry(:key, :value) in run.reservations.entries) {
      sums[key] = (sums[key] ?? 0) + value;
    }
  }
  return sums;
}
