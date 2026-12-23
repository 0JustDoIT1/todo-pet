import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/species.dart';
import 'package:todo_pet/features/pet/ui/paw_print.dart';

/// 계열 발자국 그림 (ART_PROMPTS 18장): 모든 계열에 자기 그림이 있다.
void main() {
  test('모든 계열에 자기 발자국 그림이 있고, 모르는 계열은 고양이 것', () {
    final paths = <String>{};
    for (final s in allSpecies) {
      final path = pawAsset(s.id);
      expect(File(path).existsSync(), isTrue, reason: path);
      paths.add(path);
    }
    expect(paths, hasLength(allSpecies.length));
    expect(pawAsset('unknown'), pawAsset('cat'));
  });
}
