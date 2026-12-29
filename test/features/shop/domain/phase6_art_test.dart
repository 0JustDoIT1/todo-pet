import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/home/domain/day_phase.dart';
import 'package:todo_pet/features/home/ui/room_background.dart';
import 'package:todo_pet/features/pet/domain/foods.dart';
import 'package:todo_pet/features/pet/domain/pet_skins.dart';
import 'package:todo_pet/features/pet/domain/prop_play_rules.dart';
import 'package:todo_pet/features/pet/domain/species.dart';
import 'package:todo_pet/features/pet/ui/pet_sprite.dart';
import 'package:todo_pet/features/shop/domain/pet_flair.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import 'package:todo_pet/features/shop/domain/theme_set_rules.dart';

/// Phase 6-2 그림 적용 (PRD 3.31~3.34, docs/ART_PROMPTS.md 20~25장).
void main() {
  (int, int) pngSize(String path) {
    final head = ByteData.sublistView(File(path).readAsBytesSync(), 0, 24);
    return (head.getUint32(16), head.getUint32(20));
  }

  test('기본을 뺀 일반 테마는 배경 1 + 소품 8', () {
    for (final t in ItemTheme.values.where((t) => t != ItemTheme.basic)) {
      final items = [
        for (final i in shopItems)
          if (i.theme == t && i.limited == null && i.footprints == null) i,
      ];
      expect(
        items.where((i) => i.kind == ItemKind.background),
        hasLength(1),
        reason: t.name,
      );
      expect(
        items.where((i) => i.kind == ItemKind.prop),
        hasLength(8),
        reason: t.name,
      );
    }
  });

  test('테마 3차 배경 가격·등급 (PRD 3.34)', () {
    const c = ItemRarity.common, r = ItemRarity.rare;
    final expected = {
      'bg_bakery': (300, c, ItemTheme.bakery),
      'bg_music': (500, r, ItemTheme.music),
      'bg_workshop': (300, c, ItemTheme.workshop),
      'bg_bathroom': (500, r, ItemTheme.bathroom),
    };
    for (final e in expected.entries) {
      final item = shopItemById(e.key)!;
      expect((item.price, item.rarity, item.theme), e.value, reason: e.key);
    }
  });

  test('모든 소품은 행동이 있고 그림 64×64가 있다', () {
    for (final item in shopItems.where((i) => i.kind == ItemKind.prop)) {
      expect(PropPlayRules.actionFor(item.id), isNotNull, reason: item.id);
      final path = 'assets/props/${item.id}.png';
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(pngSize(path), (64, 64), reason: path);
    }
  });

  test('테마 3차도 칭호와 방 분위기가 있다', () {
    for (final t in [
      ItemTheme.bakery,
      ItemTheme.music,
      ItemTheme.workshop,
      ItemTheme.bathroom,
    ]) {
      expect(ThemeSetRules.ofTheme(t), isNotNull, reason: t.name);
      final bg = ThemeSetRules.ofTheme(t)!.background!.id;
      expect(AmbienceRules.of(bg), isNotNull, reason: t.name);
    }
  });

  test('모든 배경은 밤 그림(256×512)이 있다', () {
    for (final id in allBackgroundIds) {
      expect(DayPhaseRules.nightArt, contains(id));
      final path = roomBackgroundAsset(id, night: true);
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(pngSize(path), (256, 512), reason: path);
    }
  });

  test('테마 먹이 24개는 모두 그림이 있어 상점에서 판다', () {
    expect(themeFoods, hasLength(24));
    expect(themeFoodsOnSale, hasLength(24));
    final themes = {for (final f in themeFoods) f.themeId};
    expect(themes, {
      for (final t in ItemTheme.values)
        if (t != ItemTheme.basic) t.name,
    });
    for (final f in themeFoods) {
      final path = 'assets/food/${f.id}.png';
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(pngSize(path), (32, 32), reason: path);
    }
  });

  test('모든 계열은 소품 자세 시트가 기본색·색상 1~3단계 모두 384×64', () {
    expect(petPoseArtSpecies, {for (final s in allSpecies) s.id});
    for (final species in petPoseArtSpecies) {
      final skins = <String?>[null, ...skinsFor(species).map((s) => s.id)];
      for (final skin in skins) {
        for (var stage = 1; stage <= 3; stage++) {
          final path = petPosesSheetPath(
            speciesId: species,
            stage: stage,
            skinId: skin,
          );
          expect(File(path).existsSync(), isTrue, reason: path);
          expect(pngSize(path), (384, 64), reason: path);
        }
      }
    }
  });

  test('새 톡톡 효과 4개와 분위기 입자 3개는 그림이 있다', () {
    for (final id in ['trail_clover', 'trail_feather', 'trail_candy']) {
      expect(petFlairs.any((f) => f.id == id), isTrue, reason: id);
    }
    expect(petFlairs.any((f) => f.id == 'trail_cloud'), isTrue);
    for (final p in [
      Particle.clover,
      Particle.feather,
      Particle.candy,
      Particle.cloud,
      Particle.flour,
      Particle.sawdust,
      Particle.foam,
    ]) {
      final path = 'assets/particles/${p.name}.png';
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });
}
