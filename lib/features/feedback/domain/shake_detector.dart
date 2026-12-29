import 'package:meta/meta.dart';

/// Tells a shaken phone from one that is carried or put down (K5).
///
/// It counts pushes: the acceleration rises above [pushThreshold]. Three
/// pushes within [window] are shaking; pushes closer than [minGap] count once.
/// Each reading gives a new detector.
@immutable
class ShakeDetector {
  /// Creates a detector that has seen nothing yet.
  const new() : _pushes = const [], _isAbove = false, isShaken = false;

  const new _(this._pushes, {required this._isAbove, this.isShaken = false});

  /// Above this many m/s², without gravity, a push goes on.
  static const pushThreshold = 15.0;

  /// Three pushes must fall into this time.
  static const window = Duration(seconds: 1);

  /// Pushes closer than this count once.
  static const minGap = Duration(milliseconds: 100);

  static const _pushesForShake = 3;

  final List<Duration> _pushes;
  final bool _isAbove;

  /// Whether the last reading completed a shake. The next one starts anew.
  final bool isShaken;

  /// The detector after the acceleration [force], measured [at] a time since
  /// any fixed start.
  ShakeDetector next(double force, {required Duration at}) {
    if (force <= pushThreshold) return ._(_pushes, isAbove: false);
    if (_isAbove || (_pushes.isNotEmpty && at - _pushes.last < minGap)) {
      return ._(_pushes, isAbove: true);
    }
    final pushes = [..._pushes.where((push) => at - push <= window), at];
    return pushes.length < _pushesForShake
        ? ._(pushes, isAbove: true)
        : const ._([], isAbove: true, isShaken: true);
  }
}
