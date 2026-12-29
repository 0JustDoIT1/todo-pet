import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

/// 아이템 테마 (PRD 3.8, Phase 4).
void main() {
  test('테마 순서대로 묶고, 아이템이 없는 테마는 뺀다', () {
    for (final kind in [ItemKind.background, ItemKind.prop]) {
      final groups = itemsByTheme(kind);
      // 테마 순서를 지킨다.
      final order = [for (final (t, _) in groups) t.index];
      expect(order, [...order]..sort(), reason: '$kind');
      for (final (theme, list) in groups) {
        expect(list, isNotEmpty, reason: '$kind $theme');
        expect(list.every((i) => i.kind == kind && i.theme == theme), isTrue);
      }
      // 빠진 일반 아이템 없이 모두 들어간다(한정·교환소 아이템은 테마 묶음에 없음).
      expect(
        groups.expand((g) => g.$2).length,
        shopItems
            .where(
              (i) =>
                  i.kind == kind && i.limited == null && i.footprints == null,
            )
            .length,
      );
    }
  });

  test('기존 작은 텐트는 캠핑 테마, 나머지 기존 아이템은 기본', () {
    expect(shopItemById('prop_tent')!.theme, ItemTheme.camping);
    for (final id in ['bg_mint', 'bg_cloud', 'prop_cushion', 'prop_aquarium']) {
      expect(shopItemById(id)!.theme, ItemTheme.basic, reason: id);
    }
  });

  test('Phase 4 테마 처음 아이템(배경 1 + 소품 3, 캠핑은 텐트 포함 4) 가격·등급은 결정 기록대로', () {
    // 6-2에서 테마마다 소품 8개로 늘어 처음 아이템만 본다 (8개는 phase6_art_test).
    Map<String, (int, ItemRarity)> of(ItemTheme t) => {
      for (final i in shopItems)
        if (i.theme == t && _phase4.contains(i.id)) i.id: (i.price, i.rarity),
    };
    const c = ItemRarity.common, r = ItemRarity.rare;
    expect(of(ItemTheme.cafe), {
      'bg_cafe': (300, c),
      'prop_coffee_sack': (80, c),
      'prop_cafe_table': (120, c),
      'prop_rattan_bed': (200, r),
    });
    expect(of(ItemTheme.camping), {
      'prop_tent': (300, r),
      'bg_camp': (500, r),
      'prop_campfire': (250, r),
      'prop_log_stool': (100, c),
      'prop_pinecones': (80, c),
    });
    expect(of(ItemTheme.winter), {
      'bg_cabin': (300, c),
      'prop_yarn_basket': (100, c),
      'prop_blanket': (120, c),
      'prop_stove': (250, r),
    });
    expect(of(ItemTheme.hanok), {
      'bg_hanok': (500, r),
      'prop_tea_table': (250, r),
      'prop_jar': (100, c),
      'prop_jegi': (80, c),
    });
  });

  test('새 배경도 좋아하는 배경 후보에 들어간다 (PRD 3.12)', () {
    expect(
      allBackgroundIds,
      containsAll(['bg_cafe', 'bg_camp', 'bg_cabin', 'bg_hanok']),
    );
  });
}

const _phase4 = {
  'bg_cafe',
  'prop_coffee_sack',
  'prop_cafe_table',
  'prop_rattan_bed',
  'prop_tent',
  'bg_camp',
  'prop_campfire',
  'prop_log_stool',
  'prop_pinecones',
  'bg_cabin',
  'prop_yarn_basket',
  'prop_blanket',
  'prop_stove',
  'bg_hanok',
  'prop_tea_table',
  'prop_jar',
  'prop_jegi',
};
