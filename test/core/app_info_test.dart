import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/app_info.dart';

void main() {
  test('설정에 보이는 앱 버전이 pubspec.yaml 버전과 같다', () {
    final line = File(
      'pubspec.yaml',
    ).readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    final version = line.split(':')[1].trim().split('+').first;
    expect(appVersion, version);
  });
}
