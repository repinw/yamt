// What the eat page remembers (#1062, K105, K108, K110): one in-memory fake of
// the serving repository that really remembers. The pages read "Zuletzt" and
// the portions I named from here, keyed by the fingerprint of name and brand,
// never from the diary.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/own_serving_portion_repository.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';

/// What I ate of a food before, as the seed of [EatMemory]: the TOTAL I ate,
/// its unit, and the name of the portion I counted it in (null for a plain
/// amount).
class EatenBefore {
  /// A seed.
  const new({
    required this.name,
    required this.total,
    required this.unit,
    this.brand,
    this.portion,
  });

  /// The name of the food.
  final String name;

  /// The brand of the food.
  final String? brand;

  /// The total I ate last time.
  final double total;

  /// The unit of [total].
  final ConsumedUnit unit;

  /// The name of the portion I counted in, or null.
  final String? portion;

  /// The key the page reads: the fingerprint of name and brand.
  String get fingerprint => computeFoodFingerprint(name: name, brand: brand);
}

/// A call of `recordSelection`.
typedef RecordedEat = ({
  String fingerprint,
  double amount,
  double total,
  ConsumedUnit unit,
  String? label,
  bool share,
});

/// The in-memory serving repositories. It remembers the last eaten total of a
/// food and the portions I named, per fingerprint, for the one user: it is
/// both the repository of the shared and last eaten amounts and the
/// repository of my own portions.
class EatMemory
    implements
        GlobalFoodServingSuggestionRepository,
        OwnServingPortionRepository {
  /// A memory that already holds [before].
  new({Iterable<EatenBefore> before = const []}) {
    before.forEach(seed);
  }

  final Map<String, ServingSizeSuggestion> _last = {};
  final Map<String, Map<String, ServingSizeSuggestion>> _own = {};

  /// Every `recordSelection`, in order.
  final List<RecordedEat> recorded = [];

  /// Every `save` of a portion that worked: fingerprint and name.
  final List<(String, String)> savedPortions = [];

  /// Whether saving a portion fails.
  bool failSavingPortions = false;

  /// How long `readSuggestions` takes, like a slow connection.
  Duration readDelay = Duration.zero;

  /// Remembers [before] as eaten last time.
  void seed(EatenBefore before) {
    _last[before.fingerprint] = ServingSizeSuggestion(
      amount: before.total,
      unit: before.unit,
      label: before.portion,
    );
  }

  /// Remembers that I named a portion [label] of [weight] for the food.
  void seedOwn(
    String name, {
    required String label,
    required double weight,
    String? brand,
    ConsumedUnit unit = ConsumedUnit.grams,
  }) {
    (_own[computeFoodFingerprint(name: name, brand: brand)] ??= {})[label] =
        ServingSizeSuggestion(amount: weight, unit: unit, label: label);
  }

  final Map<String, List<GlobalFoodServingSuggestion>> _shared = {};

  /// What other users shared for the food: [amount] with the name [label]
  /// (null: a plain amount nobody named).
  void seedShared(
    String name, {
    required double amount,
    String? label,
    String? brand,
    ConsumedUnit unit = ConsumedUnit.grams,
  }) {
    final now = DateTime.utc(2026, 11);
    (_shared[computeFoodFingerprint(name: name, brand: brand)] ??= []).add(
      GlobalFoodServingSuggestion(
        id: 'shared-$name-$amount',
        itemKey: computeFoodFingerprint(name: name, brand: brand),
        selectionCount: 3,
        uniqueUserCount: 3,
        createdAt: now,
        updatedAt: now,
        amount: amount,
        unit: unit,
        label: label,
      ),
    );
  }

  /// The total remembered for [name] and [brand], or null.
  ServingSizeSuggestion? lastOf(String name, {String? brand}) =>
      _last[computeFoodFingerprint(name: name, brand: brand)];

  /// The portions I named of [name] and [brand], smallest first.
  List<ServingSizeSuggestion> ownOf(String name, {String? brand}) =>
      _ownSorted(computeFoodFingerprint(name: name, brand: brand));

  List<ServingSizeSuggestion> _ownSorted(String fingerprint) {
    final portions = (_own[fingerprint]?.values ?? const []).toList();
    return portions..sort((a, b) => a.amount.compareTo(b.amount));
  }

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async {
    if (readDelay > Duration.zero) {
      await Future<void>.delayed(readDelay);
    }
    return GlobalFoodServingSuggestionSet(
      personalSuggestion: _last[foodFingerprint.trim()],
      globalSuggestions: _shared[foodFingerprint.trim()] ?? const [],
    );
  }

  /// Only my own portions (review item 10).
  @override
  Future<List<ServingSizeSuggestion>> read({
    required String foodFingerprint,
  }) async {
    if (readDelay > Duration.zero) {
      await Future<void>.delayed(readDelay);
    }
    return _ownSorted(foodFingerprint.trim());
  }

  /// The memory is its own cache: it answers like [readSuggestions].
  @override
  Future<GlobalFoodServingSuggestionSet?> readCachedSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) => readSuggestions(
    foodFingerprint: foodFingerprint,
    globalFoodItemId: globalFoodItemId,
    limit: limit,
  );

  @override
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {
    final name = label?.trim();
    recorded.add((
      fingerprint: foodFingerprint.trim(),
      amount: amount,
      total: totalAmount,
      unit: unit,
      label: name == null || name.isEmpty ? null : name,
      share: share,
    ));
    _last[foodFingerprint.trim()] = ServingSizeSuggestion(
      amount: totalAmount,
      unit: unit,
      label: name == null || name.isEmpty ? null : name,
    );
  }

  @override
  Future<List<ServingSizeSuggestion>> readCached({
    required String foodFingerprint,
  }) => read(foodFingerprint: foodFingerprint);

  @override
  Future<List<ServingSizeSuggestion>> readFromServer({
    required String foodFingerprint,
  }) => read(foodFingerprint: foodFingerprint);

  @override
  Future<void> save({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) async {
    if (failSavingPortions) {
      throw StateError('Saving the portion failed.');
    }
    final key = foodFingerprint.trim();
    final name = label.trim();
    (_own[key] ??= {})[name] = ServingSizeSuggestion(
      amount: amount,
      unit: unit,
      label: name,
    );
    savedPortions.add((key, name));
  }

  /// Every `delete`: fingerprint and name (K147).
  final List<(String, String)> deletedPortions = [];

  /// Whether a delete fails for another reason than a missing connection
  /// (K147).
  bool deleteFails = false;

  /// Forgets my portion [label] of the food (K147).
  @override
  Future<void> delete({
    required String foodFingerprint,
    required String label,
  }) async {
    if (deleteFails) throw StateError('The delete failed.');
    final key = foodFingerprint.trim();
    final name = label.trim();
    _own[key]?.remove(name);
    deletedPortions.add((key, name));
  }

  /// The overrides that hand this memory to the pages.
  List<Override> get provide => [
    globalFoodServingSuggestionRepositoryProvider.overrideWithValue(this),
    ownServingPortionRepositoryProvider.overrideWithValue(this),
  ];
}
