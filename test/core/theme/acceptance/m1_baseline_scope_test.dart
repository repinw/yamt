import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../architecture/look_baseline.dart';
import '../../../architecture/look_rules.dart';

/// Files that stay on the baseline: the excluded areas of the criteria
/// (lib/core/theme/CRITERIA.md, "In scope and excluded"): the scanner
/// and the onboarding.
bool _stillExcluded(String path) {
  return RegExp('^lib/features/(scanner|onboarding)/').hasMatch(path);
}

/// The one rule whose baseline may hold in-scope files (CRITERIA.md M1,
/// exception changed 2026-12-19). Every other look-* rule stays empty.
const _ruleWithScopeExceptions = 'look-name-ellipsis';

/// The lines of an ARB file that hold an emoji, as the ARB key of the line.
List<String> _emojiKeys(String path) {
  return [
    for (final line in File(path).readAsLinesSync())
      if (lookEmojiPattern.hasMatch(line))
        RegExp(r'^\s*"([^"]+)"').firstMatch(line)?.group(1) ?? line,
  ];
}

void main() {
  test('M1: the look baseline holds no entry for a file in scope', () {
    final left = <String>[
      for (final MapEntry(key: rule, value: files) in lookBaseline.entries)
        for (final path in files.keys)
          if (rule != _ruleWithScopeExceptions &&
              !path.endsWith('.arb') &&
              !_stillExcluded(path))
            '$rule $path',
    ];
    expect(left, isEmpty);
  });

  test('M1: the emoji baseline holds only ARB lines of the onboarding', () {
    final files = lookBaseline['look-emoji']!.keys.where(
      (path) => path.endsWith('.arb'),
    );
    final keys = {for (final path in files) ..._emojiKeys(path)};
    final outside = [
      for (final key in keys)
        if (!key.startsWith('onboarding')) key,
    ];
    expect(outside, isEmpty);
    // Code outside the onboarding must not show one of those lines.
    final usedInScope = <String>[
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.startsWith('lib/l10n/') &&
            !file.path.startsWith('lib/features/onboarding/'))
          for (final key in keys)
            if (RegExp('\\.$key\\b').hasMatch(file.readAsStringSync()))
              '${file.path} $key',
    ];
    expect(usedInScope, isEmpty);
  });
}
