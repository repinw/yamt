import 'dart:math' as math;

/// The fewest letters before and after a break.
const _fewest = 3;

/// The most lines a name is wrapped into unless it has to show whole.
const _maxLines = 2;

final _spaces = RegExp(r'\s+');
final _onlyDashes = RegExp(r'^[-–—]+$');

/// What "…" may follow: a letter, a digit or a closing bracket.
final _beforeEllipsis = RegExp(r'[\p{L}\p{M}\p{N}\)\]\}]$', unicode: true);

/// Breaks words between syllables with TeX hyphenation patterns, and wraps
/// names into lines at those breaks.
class SyllableSplitter {
  /// Creates a splitter from the break patterns of a language in TeX
  /// notation, separated by white space: the letters of a pattern with, as
  /// digits between them, how strongly each place allows (odd) or forbids
  /// (even) a break. They are read at the first word.
  new(this._source);

  final String _source;
  final _known = <String, List<String>>{};

  late final Map<String, List<int>> _patterns = _read(_source);

  late final int _longestPattern = _patterns.keys.fold(
    0,
    (longest, letters) => math.max(longest, letters.length),
  );

  /// The parts of [word] between which it may break.
  List<String> partsOf(String word) => _known[word] ??= _split(word);

  /// [text] as one line of [width], as [measure] tells the width of a text:
  /// whole when it fits, else its start and "…", cut as in [linesOf].
  String oneLineOf(
    String text, {
    required double width,
    required double Function(String text) measure,
  }) => measure(text) <= width ? text : _cut(text, width, measure);

  /// The lines of [name], at most two unless [allLines], none wider than
  /// [width] unless one part alone is, as [measure] tells the width of a text.
  /// A word that fits on a line of its own stays whole; a broken one ends its
  /// line with a hyphen; a name that needs more than two lines ends the second
  /// one in "…", after at least one letter and no punctuation. A dash that
  /// would stand on a line of its own falls away.
  List<String> linesOf(
    String name, {
    required double width,
    required double Function(String text) measure,
    bool allLines = false,
  }) {
    final lines = <String>[];
    var line = '';
    for (final word in name.trim().split(_spaces)) {
      if (line.isNotEmpty &&
          measure('$line $word') > width &&
          measure(word) <= width) {
        lines.add(line);
        line = '';
      }
      var rest = partsOf(word);
      while (rest.isNotEmpty) {
        final lead = line.isEmpty ? '' : '$line ';
        String upTo(int count) {
          final text = rest.take(count).join();
          return count == rest.length || text.endsWith('-') ? text : '$text-';
        }

        var count = rest.length;
        while (count > 0 && measure('$lead${upTo(count)}') > width) {
          count--;
        }
        if (count == 0 && line.isNotEmpty) {
          lines.add(line);
          line = '';
          continue;
        }
        count = math.max(count, 1);
        line = '$lead${upTo(count)}';
        rest = rest.sublist(count);
        if (rest.isNotEmpty) {
          lines.add(line);
          line = '';
        }
      }
    }
    if (line.isNotEmpty) lines.add(line);
    if (!lines.every(_onlyDashes.hasMatch)) {
      lines.removeWhere(_onlyDashes.hasMatch);
    }
    return allLines || lines.length <= _maxLines
        ? lines
        : [lines.first, _cut(lines[1], width, measure)];
  }

  static const _digitZero = 0x30;
  static const _digitNine = 0x39;

  static Map<String, List<int>> _read(String source) {
    final patterns = <String, List<int>>{};
    for (final pattern in source.split(_spaces)) {
      if (pattern.isEmpty) continue;
      final letters = StringBuffer();
      final levels = [0];
      for (final unit in pattern.codeUnits) {
        if (unit >= _digitZero && unit <= _digitNine) {
          levels.last = unit - _digitZero;
        } else {
          letters.writeCharCode(unit);
          levels.add(0);
        }
      }
      patterns[letters.toString()] = levels;
    }
    return patterns;
  }

  List<String> _split(String word) {
    final text = '.${word.toLowerCase()}.';
    final levels = List.filled(text.length + 1, 0);
    for (var start = 0; start < text.length; start++) {
      final last = math.min(text.length, start + _longestPattern);
      for (var end = start + 1; end <= last; end++) {
        final pattern = _patterns[text.substring(start, end)] ?? const [];
        for (final (index, level) in pattern.indexed) {
          levels[start + index] = math.max(levels[start + index], level);
        }
      }
    }
    final parts = <String>[];
    var from = 0;
    for (var at = 1; at < word.length; at++) {
      final isBreak =
          word[at - 1] == '-' ||
          at >= _fewest && at <= word.length - _fewest && levels[at + 1].isOdd;
      if (!isBreak) continue;
      parts.add(word.substring(from, at));
      from = at;
    }
    return parts..add(word.substring(from));
  }

  /// [line] with "…" at its end, short enough to stay one line.
  String _cut(String line, double width, double Function(String text) measure) {
    var text = line;
    while (text.runes.length > 1 &&
        (!_beforeEllipsis.hasMatch(text) || measure('$text…') > width)) {
      text = String.fromCharCodes(text.runes.take(text.runes.length - 1))
          .trimRight();
    }
    return '$text…';
  }
}
