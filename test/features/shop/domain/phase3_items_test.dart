import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/prop_play_rules.dart';
import 'package:todo_pet/features/pet/domain/species.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

/// Phase 3 새 펫·희귀 아이템 (PRD 3.3·3.8).
void main() {
  test('새 펫 햄스터·펭귄은 상점에서만 입양하고, id로 찾을 수 있다', () {
    expect(shopSpecies.map((s) => s.id), [
      'hamster',
      'penguin',
      'fox',
      'chick',
      'bear',
      'hedgehog',
    ]);
    expect(shopSpecies.every((s) => s.shopOnly), isTrue);
    expect(starterSpecies.any((s) => s.shopOnly), isFalse);
    expect(speciesById('hamster')?.defaultName, '햄찌');
    expect(speciesById('penguin')?.defaultName, '펭이');
  });

  test('모든 펫 계열에 1~3단계 시트가 있다', () {
    for (final s in allSpecies) {
      for (var stage = 1; stage <= 3; stage++) {
        final path = 'assets/pets/${s.id}/stage$stage.png';
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  test('Phase 3 희귀·에픽: 희귀 배경 2종 500P, 희귀 소품 3종 200~300P, 에픽 배경 1종 1000P', () {
    // Phase 4 테마 아이템에도 희귀가 있어서 Phase 3 아이템만 id로 골라 확인한다.
    (int, ItemRarity) of(String id) {
      final i = shopItemById(id)!;
      return (i.price, i.rarity);
    }

    expect(of('bg_sakura'), (500, ItemRarity.rare));
    expect(of('bg_beach'), (500, ItemRarity.rare));
    for (final id in ['prop_tent', 'prop_aquarium', 'prop_musicbox']) {
      final (price, rarity) = of(id);
      expect(rarity, ItemRarity.rare, reason: id);
      expect(price >= 200 && price <= 300, isTrue, reason: id);
    }
    expect(of('bg_cloud'), (1000, ItemRarity.epic));
    expect(
      shopItems.where((i) => i.rarity == ItemRarity.epic).map((i) => i.id),
      ['bg_cloud'],
    );
    expect(shopItems.map((i) => i.id).toSet().length, shopItems.length);
  });

  test('모든 배경·소품에 그림이 있고, 소품마다 행동이 있다', () {
    for (final i in shopItems) {
      final path = i.kind == ItemKind.background
          ? 'assets/backgrounds/${i.id}.png'
          : 'assets/props/${i.id}.png';
      expect(File(path).existsSync(), isTrue, reason: path);
      if (i.kind == ItemKind.prop) {
        expect(PropPlayRules.actionFor(i.id), isNotNull, reason: i.id);
      }
    }
  });
}
