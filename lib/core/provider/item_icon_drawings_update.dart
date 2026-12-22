import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/item_icon_repository.dart';

part 'item_icon_drawings_update.g.dart';

const _logName = 'ItemIconDrawingsUpdate';

/// Brings new drawings of the icons from the server (#967): when an answer
/// names another state of them, once per app start when an item shows an icon
/// that no drawing on this device covers, and when "Icon ändern" opens while
/// this start does not know the newest state yet. Failures are silent for the
/// user.
@Riverpod(keepAlive: true)
class ItemIconDrawingsUpdate extends _$ItemIconDrawingsUpdate {
  /// The state of the drawings on this device, once read.
  String? _onDevice;
  Future<void>? _fetching;

  /// Whether this start needs no check for an icon without a drawing.
  bool _checked = false;

  /// Whether this start knows that the drawings on this device are the
  /// server's newest.
  bool _current = false;

  @override
  void build() {}

  /// Items show the drawn [icons].
  void shows(Set<String> icons) {
    if (!_checked) unawaited(_check(icons));
  }

  /// The server named the state [pictures] of its drawings.
  void named(String pictures) => unawaited(_update(pictures));

  /// The user is about to choose an icon: asks for the newest drawings, again
  /// at the next call after a failure. No name is sent.
  void checkForNewest() {
    if (!_current) unawaited(_fetch());
  }

  Future<void> _check(Set<String> icons) async {
    try {
      final subscription = ref.listen(
        itemIconDrawingsProvider.future,
        (_, _) {},
      );
      final Map<String, String> drawings;
      try {
        drawings = await subscription.read();
      } finally {
        subscription.close();
      }
      if (!ref.mounted || _checked || icons.every(drawings.containsKey)) return;
      _checked = true;
      await _fetch();
    } on Object catch (error) {
      _logFailure(error);
    }
  }

  Future<void> _update(String pictures) async {
    try {
      await _fetching;
      final onDevice = _onDevice ?? await _readState();
      _onDevice ??= onDevice;
      if (!ref.mounted) return;
      _current = pictures == _onDevice;
      if (_current) return;
      _checked = true;
      await _fetch();
    } on Object catch (error) {
      _logFailure(error);
    }
  }

  Future<String> _readState() async {
    final repository = ref.read(itemIconRepositoryProvider);
    try {
      final saved = await repository.loadSavedIconSet();
      if (saved != null) return saved.pictures;
    } on Object catch (error) {
      _logFailure(error);
    }
    return (await repository.loadBundledIconSet()).pictures;
  }

  /// Fetches the drawings; a fetch that runs already is waited for.
  Future<void> _fetch() => _fetching ??= _fetchOnce().whenComplete(() {
    _fetching = null;
  });

  Future<void> _fetchOnce() async {
    try {
      final iconSet = await ref
          .read(itemIconRepositoryProvider)
          .updateSavedIconSet();
      if (!ref.mounted) return;
      _onDevice = iconSet.pictures;
      _checked = true;
      _current = true;
      ref.invalidate(itemIconDrawingsProvider);
    } on Object catch (error) {
      _logFailure(error);
    }
  }

  void _logFailure(Object error) =>
      log('Updating drawings failed (${error.runtimeType}).', name: _logName);
}
