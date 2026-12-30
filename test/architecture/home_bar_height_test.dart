import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The only files that may name the measures of the home bottom bar.
const _allowedFiles = <String>{
  'lib/core/constants/app_graphit_constants.dart',
  'lib/core/widgets/home_bar_bottom_margin.dart',
  'lib/core/widgets/home_bottom_nav_bar.dart',
  'lib/features/home/home_page.dart',
};

const _barMeasures = <String>[
  'navBarHeight',
  'navBarBottomMargin',
  'navBarGestureMargin',
  'navBarFade',
];

void main() {
  test('only the bar and the home shell know the height of the bar', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/');
      if (_allowedFiles.contains(path)) {
        continue;
      }
      final content = file.readAsStringSync();
      for (final measure in _barMeasures) {
        if (content.contains(measure)) {
          offenders.add('$path uses $measure');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Pages never guess the height of the home bar. Read the bottom '
          'padding of the MediaQuery or use homeShellPageBottomPadding, which '
          'the home shell fills with the measured bar height.',
    );
  });
}
