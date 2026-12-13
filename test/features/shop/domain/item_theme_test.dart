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
      // 빠진 아이템 없이 모두 들어간다.
      expect(
        groups.expand((g) => g.$2).length,
        shopItems.where((i) => i.kind == kind).length,
      );
    }
  });

  test('기존 작은 텐트는 캠핑 테마, 나머지 기존 아이템은 기본', () {
    expect(shopItemById('prop_tent')!.theme, ItemTheme.camping);
    for (final id in ['bg_mint', 'bg_cloud', 'prop_cushion', 'prop_aquarium']) {
      expect(shopItemById(id)!.theme, ItemTheme.basic, reason: id);
    }
  });
}
