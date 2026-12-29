import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SB2: every page with a bottomNavigationBar marks it for the snack '
      'bar', () {
    final offenders = [
      for (final file
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart')))
        if (file.readAsStringSync() case final source
            when source.contains(
                  RegExp(r'^\s*bottomNavigationBar:', multiLine: true),
                ) &&
                !source.contains('AppSnackBarFloor('))
          file.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason:
          'Wrap the bar in AppSnackBarFloor, so a snack bar stands above it '
          'and never covers its button (core/widgets CRITERIA SB2).',
    );
  });

  test('SB2: every message is the snack bar of the app', () {
    final offenders = [
      for (final file
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart')))
        if (file.readAsStringSync().contains(RegExp(r'[^a-zA-Z_]SnackBar\(')))
          file.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason: 'Use showAppSnackBar, which docks at the bottom.',
    );
  });
}
