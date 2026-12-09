import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/pet_skins.dart';
import 'package:todo_pet/features/pet/domain/species.dart';
import 'package:todo_pet/features/pet/ui/pet_sprite.dart';

/// 모션 시트(PRD 3.18, docs/ART_PROMPTS.md 12장)가 기본색·색상 모두 1~3단계 있고,
/// 크기가 256×64(1행 4칸)여야 한다. 없으면 모션 중 그림이 깨진다.
void main() {
  test('모션 시트가 있는 계열은 기본색·색상 1~3단계 모두 256×64', () {
    for (final species in petMoveArtSpecies) {
      final skins = <String?>[null, ...skinsFor(species).map((s) => s.id)];
      for (final skin in skins) {
        for (var stage = 1; stage <= 3; stage++) {
          final path = petMovesSheetPath(
            speciesId: species,
            stage: stage,
            skinId: skin,
          );
          final file = File(path);
          expect(file.existsSync(), isTrue, reason: path);
          // PNG 머리말 IHDR: 16~19바이트 너비, 20~23바이트 높이
          final head = ByteData.sublistView(file.readAsBytesSync(), 0, 24);
          expect(head.getUint32(16), 256, reason: path);
          expect(head.getUint32(20), 64, reason: path);
        }
      }
    }
  });

  test('모션 시트 경로는 기본 시트와 같은 단계·색상 규칙', () {
    expect(
      petMovesSheetPath(speciesId: 'cat', stage: 2),
      'assets/pets/cat/stage2_moves.png',
    );
    expect(
      petMovesSheetPath(speciesId: 'cat', stage: 5, skinId: 'cat_gray'),
      'assets/pets/cat/stage3_moves_gray.png',
    );
    // 다른 계열 색상은 기본색으로
    expect(
      petMovesSheetPath(speciesId: 'dog', stage: 1, skinId: 'cat_gray'),
      'assets/pets/dog/stage1_moves.png',
    );
  });

  test('모든 계열에 모션 시트가 있다', () {
    expect(petMoveArtSpecies, allSpecies.map((s) => s.id).toSet());
  });
}
