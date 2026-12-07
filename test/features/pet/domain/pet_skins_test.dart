import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/pet_skins.dart';
import 'package:todo_pet/features/pet/domain/species.dart';

/// 색상마다 1~3단계 그림 파일이 있어야 한다 (없으면 앱에서 그림이 깨진다).
void main() {
  test('모든 색상에 1~3단계 시트가 있다', () {
    for (final skin in petSkins) {
      for (var stage = 1; stage <= 3; stage++) {
        final path =
            'assets/pets/${skin.speciesId}/stage${stage}_${skin.variant}.png';
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  test('모든 계열(새 펫 포함)에 색상이 3개씩, id가 겹치지 않는다', () {
    for (final species in allSpecies) {
      expect(skinsFor(species.id), hasLength(3), reason: species.id);
    }
    expect(petSkins.map((s) => s.id).toSet(), hasLength(petSkins.length));
  });
}
