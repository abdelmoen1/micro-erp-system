import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// A button's or chip's own TextStyle replaces the theme's, so without a family it shows in the
// phone's system font instead of IBM Plex Sans Arabic.
void main() {
  test('button and chip text styles name the app font', () {
    final pattern = RegExp(r'(textStyle|labelStyle):\s*(const\s+)?TextStyle\((?!\s*fontFamily)');
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) offenders.add('${file.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty, reason: 'add fontFamily: AppTheme.fontFamily');
  });
}
