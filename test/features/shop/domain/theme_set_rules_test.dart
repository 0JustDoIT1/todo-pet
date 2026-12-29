import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/shop/domain/limited_rules.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import 'package:todo_pet/features/shop/domain/theme_set_rules.dart';

/// 테마 모으기 (PRD 3.30).
void main() {
  test('기본을 뺀 일반 테마 12개 + 계절·기념일 7개, 키·칭호가 겹치지 않는다', () {
    final all = ThemeSetRules.all;
    expect(all.where((s) => s.theme != null), hasLength(12));
    expect(all.where((s) => s.period != null), hasLength(7));
    expect(all.any((s) => s.theme == ItemTheme.basic), isFalse);
    expect({for (final s in all) s.key}, hasLength(all.length));
    expect({for (final s in all) s.title}, hasLength(all.length));
    for (final s in all) {
      expect(s.items, isNotEmpty, reason: s.id);
      expect(ThemeSetRules.byKey(s.key), same(s));
    }
  });

  test('일반 테마는 배경 1개 + 소품, 계절은 소품만', () {
    final cafe = ThemeSetRules.ofTheme(ItemTheme.cafe)!;
    expect(cafe.background?.id, 'bg_cafe');
    expect(cafe.props.map((p) => p.id), contains('prop_coffee_sack'));
    final xmas = ThemeSetRules.all.firstWhere(
      (s) => s.period == LimitedPeriod.christmas,
    );
    expect(xmas.background, isNull);
    expect(xmas.props, hasLength(2));
  });

  test('다 가져야 완성', () {
    final cafe = ThemeSetRules.ofTheme(ItemTheme.cafe)!;
    final ids = {for (final i in cafe.items) i.id};
    expect(ThemeSetRules.complete(cafe, ids), isTrue);
    expect(ThemeSetRules.complete(cafe, ids.skip(1).toSet()), isFalse);
  });

  test('테마 방 다 꾸미기: 그 테마 배경 + 그 테마 소품 모두 놓음', () {
    final cafe = ThemeSetRules.ofTheme(ItemTheme.cafe)!;
    final props = {for (final p in cafe.props) p.id};
    expect(ThemeSetRules.fullRoom('bg_cafe', props), isTrue);
    expect(ThemeSetRules.fullRoom('bg_cafe', props.skip(1).toSet()), isFalse);
    expect(ThemeSetRules.fullRoom('bg_camp', props), isFalse);
    expect(ThemeSetRules.fullRoom(null, props), isFalse);
    expect(ThemeSetRules.fullRoom(defaultBackgroundId, props), isFalse);
  });

  test('테마 방 분위기: 일반 테마 배경마다 있고, 기본·일반 배경은 없다 (PRD 3.33)', () {
    for (final s in ThemeSetRules.all.where((s) => s.theme != null)) {
      expect(AmbienceRules.of(s.background!.id), isNotNull, reason: s.id);
    }
    expect(AmbienceRules.of('bg_cafe')!.particle, isNull); // 커피 김은 코드로
    expect(AmbienceRules.of(defaultBackgroundId), isNull);
    expect(AmbienceRules.of('bg_mint'), isNull);
    expect(AmbienceRules.of(null), isNull);
  });
}
