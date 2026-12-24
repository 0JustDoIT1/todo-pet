import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/ui/pet_flair_widgets.dart';
import 'package:todo_pet/features/shop/domain/pet_flair.dart';

/// 입자 그림 (ART_PROMPTS 19장): 그림이 있다고 한 입자는 모두 파일이 있다.
void main() {
  test('그림이 있는 입자는 snake_case 파일이 모두 있다', () {
    expect(
      particleAsset(Particle.cherryBlossom),
      'assets/particles/cherry_blossom.png',
    );
    for (final p in particleArtReady) {
      expect(File(particleAsset(p)).existsSync(), isTrue, reason: p.name);
    }
  });

  test('톡톡 효과·반짝임 꾸밈의 입자는 그림이 있거나 코드로 그린다', () {
    for (final f in petFlairs) {
      final p = f.particle;
      if (p == null) continue;
      expect(
        particleArtReady.contains(p) ||
            p == Particle.firefly ||
            p == Particle.rainbowPaw,
        isTrue,
        reason: f.id,
      );
    }
  });
}
