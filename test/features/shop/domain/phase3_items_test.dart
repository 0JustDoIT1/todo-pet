import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/prop_play_rules.dart';
import 'package:todo_pet/features/pet/domain/species.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

/// Phase 3 새 펫·희귀 아이템 (PRD 3.3·3.8).
void main() {
  test('새 펫 햄스터·펭귄은 상점에서만 입양하고, id로 찾을 수 있다', () {
    expect(shopSpecies.map((s) => s.id), ['hamster', 'penguin']);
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

  test('등급별 수와 가격: 희귀 배경 2종 500P, 희귀 소품 3종 200~300P, 에픽 배경 1종 1000P', () {
    Iterable<ShopItem> of(ItemKind k, ItemRarity r) =>
        shopItems.where((i) => i.kind == k && i.rarity == r);
    expect(of(ItemKind.background, ItemRarity.rare).map((i) => i.price), [
      500,
      500,
    ]);
    final rareProps = of(ItemKind.prop, ItemRarity.rare);
    expect(rareProps.length, 3);
    expect(rareProps.every((i) => i.price >= 200 && i.price <= 300), isTrue);
    expect(of(ItemKind.background, ItemRarity.epic).map((i) => i.price), [
      1000,
    ]);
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
