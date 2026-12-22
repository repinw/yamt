import 'dart:async';
import 'dart:developer' show log;

import 'package:json_annotation/json_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/data/diary_dashboard_layout_repository.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_background.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_pace_marker_controller.dart';

part 'diary_dashboard_layout_controller.g.dart';

const _logName = 'DiaryDashboardLayoutController';

/// The diary dashboard layout of the signed-in user, resolved against
/// [diaryDashboardTileSpecs]. Drags change it live; [save] stores it.
///
/// The actions that save return false when the layout was not saved; the
/// layout on screen keeps the change, except for [setBackground].
///
/// The view "Balken" of the food list belongs to the pace marker: the layout
/// never shows it while the marker is off, turning the marker off switches
/// the view to "Liste", and choosing "Balken" or resetting the layout turns
/// the marker on. This controller keeps the rule, so it lives while the diary
/// page does, as the marker's switch does.
@riverpod
class DiaryDashboardLayoutController extends _$DiaryDashboardLayoutController {
  /// Whether the view "Liste" that the pace rule forced is not saved yet,
  /// because the layout arrived in "Balken" or its save failed. The marker
  /// turning on saves it, so "Balken" does not come back by itself.
  bool _forcedListUnsaved = false;

  @override
  DiaryDashboardLayout build() {
    final marker = ref.listen(diaryPaceMarkerControllerProvider, (_, on) {
      if (!on) {
        state = _paceRuled(state, markerOn: on);
        unawaited(_saveForcedList());
      } else if (_forcedListUnsaved) {
        unawaited(_saveForcedList());
      }
    });
    final stored = _stored();
    final layout = _paceRuled(stored, markerOn: marker.read());
    _forcedListUnsaved = layout != stored;
    if (_forcedListUnsaved) {
      // A save is no change of this provider's state, but it waits until the
      // build is done.
      unawaited(
        Future.microtask(() async {
          if (ref.mounted) await _saveForcedList();
        }),
      );
    }
    return layout;
  }

  /// [layout] as the pace rule allows it: while the marker is off, the food
  /// list is in "Liste", shown or stacked. Every way a layout comes in or a
  /// tile comes back goes through here.
  DiaryDashboardLayout _paceRuled(
    DiaryDashboardLayout layout, {
    required bool markerOn,
  }) => markerOn
      ? layout
      : layout.withMode(DiaryTileIds.entries, DiaryTileModes.list);

  Future<void> _saveForcedList() async {
    // Nobody signed in has no layout to save; the next sign-in builds again.
    if (ref.read(authStateChangesProvider).asData?.value == null) return;
    _forcedListUnsaved = !await save();
  }

  DiaryDashboardLayout _stored() {
    final repository = ref.watch(diaryDashboardLayoutRepositoryProvider);
    try {
      final saved = repository.cachedLayout();
      if (saved != null) return saved.resolve(diaryDashboardTileSpecs);
    } on FormatException catch (error, stackTrace) {
      log(
        'Stored diary dashboard layout is unreadable; showing the default.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    } on CheckedFromJsonException catch (error, stackTrace) {
      log(
        'Stored diary dashboard layout has the wrong shape; showing the '
        'default.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
    return DiaryDashboardLayout.initial(diaryDashboardTileSpecs);
  }

  /// Moves tile [id] to [index] without saving, for a running drag.
  void move(String id, int index) => state = state.move(id, index);

  /// Puts tile [id] at grid [column] without saving, for a running drag.
  void pin(String id, int? column) {
    final tile = state.tiles.where((t) => t.id == id).firstOrNull;
    if (tile == null || tile.column == column) return;
    state = state.update(tile.atColumn(column));
  }

  /// Gives tile [id] the [size] without saving, for a running resize.
  void resize(String id, DiaryTileSize size) {
    final tile = _placement(id);
    if (tile == null || tile.size == size) return;
    state = state.update(tile.copyWith(size: size));
  }

  /// Switches tile [id] to display mode [mode] and saves.
  Future<bool> setMode(String id, String mode) {
    state = state.withMode(id, mode);
    if (id == DiaryTileIds.entries && mode == DiaryTileModes.bars) {
      unawaited(
        ref
            .read(diaryPaceMarkerControllerProvider.notifier)
            .show(visible: true),
      );
    }
    return save();
  }

  /// Gives tile [id] its background back or takes it off, and saves. A
  /// layout that was not saved goes back to what it was, so the switch that
  /// asked for the change does not stay flipped.
  Future<bool> setBackground(String id, {required bool on}) async {
    final before = state;
    final changed = state.withBackground(id, on: on);
    state = changed;
    final saved = await save();
    if (!saved && ref.mounted && state == changed) state = before;
    return saved;
  }

  /// Gives tile [id] the [size] and saves.
  Future<bool> setSize(String id, DiaryTileSize size) {
    resize(id, size);
    return save();
  }

  /// Hides tile [id] and saves; the first tile of its stack takes its
  /// place.
  Future<bool> hide(String id) {
    state = state.hideBottom(id);
    return save();
  }

  /// Lays tile [id] on the stack of tile [host] and saves. A tile that the
  /// dashboard shows keeps its view; a hidden one takes its default view.
  Future<bool> stackOn(String host, String id) {
    final spec = diaryDashboardTileSpecs.where((s) => s.id == id).firstOrNull;
    if (spec != null) {
      state = _paceRuled(
        state.stackOn(host, id, _placement(id)?.mode ?? spec.defaultMode),
        markerOn: ref.read(diaryPaceMarkerControllerProvider),
      );
    }
    return save();
  }

  /// Takes tile [id] off the stack of tile [host], hides it and saves.
  Future<bool> unstack(String host, String id) {
    state = state.unstack(host, id);
    return save();
  }

  /// Shows the hidden tile [id] at the end and saves.
  Future<bool> show(String id) {
    final spec = diaryDashboardTileSpecs.where((s) => s.id == id).firstOrNull;
    if (spec != null) {
      state = _paceRuled(
        state.show(spec),
        markerOn: ref.read(diaryPaceMarkerControllerProvider),
      );
    }
    return save();
  }

  /// Goes back to the default layout and forgets the saved one.
  Future<bool> reset() {
    unawaited(
      ref.read(diaryPaceMarkerControllerProvider.notifier).show(visible: true),
    );
    state = DiaryDashboardLayout.initial(diaryDashboardTileSpecs);
    return _guard(
      'Failed to delete the diary dashboard layout.',
      (repository) => repository.deleteLayout(),
    );
  }

  /// Saves the current layout.
  Future<bool> save() {
    final layout = state;
    return _guard(
      'Failed to save the diary dashboard layout.',
      (repository) => repository.saveLayout(layout),
    );
  }

  Future<bool> _guard(
    String failure,
    Future<void> Function(DiaryDashboardLayoutRepository repository) write,
  ) async {
    final result = await AsyncValue.guard(
      () => write(ref.read(diaryDashboardLayoutRepositoryProvider)),
    );
    if (result case AsyncError(:final error, :final stackTrace)) {
      log(failure, name: _logName, error: error, stackTrace: stackTrace);
    }
    return !result.hasError;
  }

  DiaryTilePlacement? _placement(String id) =>
      state.tiles.where((t) => t.id == id).firstOrNull;
}
