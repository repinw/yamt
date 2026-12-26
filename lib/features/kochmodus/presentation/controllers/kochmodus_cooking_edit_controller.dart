import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/features/cookbook_new/domain/ingredient_input_split.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_sources.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_holds.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/recipes_exceptions.dart';

part 'kochmodus_cooking_edit_controller.g.dart';

/// The open "Für dieses Kochen ändern": the cooking as it will be, whether it
/// differs from the stored one, and the last split of a typed line.
typedef KochmodusCookingEdit = ({
  KochmodusView view,
  bool hasChanges,
  ({String text, int count})? split,
  bool isSaving,
});

/// Holds the changes of "Für dieses Kochen ändern" of the cooking [runId]
/// until the cook takes them. The state is `null` when there is no such run.
@riverpod
class KochmodusCookingEditController extends _$KochmodusCookingEditController {
  final _sources = KochmodusSources();
  final _changes = <CookingEditChange>[];
  late CookingEditStock _stock;
  CookRun? _stored;
  ({String text, int count})? _split;
  bool _isSaving = false;

  @override
  FutureOr<KochmodusCookingEdit?> build(String runId) {
    final target = KochmodusTarget.run(runId);
    _sources.watch(ref, target, _stored);
    final items = ref.watch(inventoryItemsProvider).requireValue;
    final parser = ref.watch(templateIngredientParserProvider);
    _stored =
        _sources.runs.firstWhereOrNull((run) => run.id == runId) ?? _stored;
    _stock = (
      items: items,
      // Only a line that is not "nicht gewogen" is checked here.
      otherReservations: cookFirmTakes(
        _sources.runs.where((run) => run.id != runId),
      ),
      parser: parser,
      refill: _sources.refillTakes,
    );
    return _compose();
  }

  /// Takes [change] into the cooking that shows.
  void change(CookingEditChange change) {
    // Stepping the portions up and down counts once.
    if (change is CookingPortionsChange &&
        _changes.lastOrNull is CookingPortionsChange) {
      _changes.removeLast();
    }
    _changes.add(change);
    _split = null;
    _emit();
  }

  /// Adds the typed [text] as open lines; a comma or semicolon splits it into
  /// several, which [mergeSplit] takes back.
  void addIngredients(String text) {
    final lines = splitIngredientInput(text);
    if (lines.isEmpty) return;
    for (final line in lines) {
      _changes.add(CookingAddChange(_newLine(line)));
    }
    _split = lines.length > 1 ? (text: text.trim(), count: lines.length) : null;
    _emit();
  }

  /// Puts the lines of the last split back as the one line that was typed.
  void mergeSplit() {
    if (_split case final split?) {
      _changes.removeRange(_changes.length - split.count, _changes.length);
      change(CookingAddChange(_newLine(split.text)));
    }
  }

  /// Applies the changes to the freshest stored run. A cooking that ended
  /// meanwhile stays ended and the state turns `null`. Returns `false` when
  /// storing failed.
  Future<bool> apply() async {
    if (_changes.isEmpty) return true;
    final changes = [..._changes];
    final stock = _stock;
    final repository = ref.read(cookRunRepositoryProvider);
    final link = ref.keepAlive();
    _isSaving = true;
    _emit();
    try {
      await repository.mutate(
        runId,
        (run) => changes.fold(run, (run, change) => change.apply(run, stock)),
      );
      _changes.clear();
      return true;
    } on CookRunGoneException {
      _changes.clear();
      _stored = null;
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Changing the cooking failed.',
        name: 'KochmodusCookingEditController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      _isSaving = false;
      if (ref.mounted) _emit();
      link.close();
    }
  }

  CookRunLine _newLine(String text) =>
      kochmodusNewLine(text, CookLineOrigin.added, id: const Uuid().v4());

  void _emit() => state = AsyncData(_compose());

  KochmodusCookingEdit? _compose() {
    final stored = _stored;
    if (stored == null) return null;
    final run = _changes.fold(
      stored,
      (run, change) => change.apply(run, _stock),
    );
    return (
      view: _sources.view(
        run,
        saved: true,
        ended: false,
        rejected: 0,
        busy: false,
        reopened: false,
        finished: null,
        tab: null,
        guide: null,
      ),
      hasChanges: run != stored,
      split: _split,
      isSaving: _isSaving,
    );
  }
}
