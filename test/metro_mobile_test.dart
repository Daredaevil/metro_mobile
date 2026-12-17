import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lib stays free of material, cupertino, radius, and shadow', () {
    const banned = <String>[
      'package:flutter/material.dart',
      'package:flutter/cupertino.dart',
      'BorderRadius',
      'BoxShadow',
    ];
    final hits = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      for (final token in banned) {
        if (text.contains(token)) hits.add('${entity.path} contains $token');
      }
    }
    expect(hits, isEmpty);
  });
}
