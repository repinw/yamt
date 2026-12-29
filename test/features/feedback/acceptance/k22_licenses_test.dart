import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/config/painter_licenses.dart';

void main() {
  testWidgets('K22: the licence page lists feedback and painter in full', (
    tester,
  ) async {
    registerPainterLicenses();
    final texts = <String, String>{};
    await tester.runAsync(() async {
      await for (final entry in LicenseRegistry.licenses) {
        for (final package in entry.packages) {
          texts[package] = entry.paragraphs.map((p) => p.text).join('\n');
        }
      }
    });

    expect(texts['feedback'], contains('Copyright 2021 Jonas Uekötter'));
    expect(texts['feedback'], contains('Apache License'));
    expect(texts['painter'], contains('Tomasz Marzeion'));
    expect(texts['painter'], contains('Redistributions in binary form'));
  });
}
