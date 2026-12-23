import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/accessory_anchors.dart';
import 'package:todo_pet/features/pet/domain/prop_play_rules.dart';
import 'package:todo_pet/features/pet/domain/species.dart';
import 'package:todo_pet/features/shop/domain/limited_rules.dart';
import 'package:todo_pet/features/shop/domain/pet_wear.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

void main() {
  group('계절·기념일 기간 (PRD 3.28)', () {
    test('계절은 달로 나눈다 (겨울은 12~2월)', () {
      expect(
        LimitedRules.isOpen(LimitedPeriod.spring, DateTime(2027, 3, 1)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.spring, DateTime(2027, 6, 1)),
        isFalse,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.summer, DateTime(2027, 8, 31)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.autumn, DateTime(2027, 11, 30)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.winter, DateTime(2027, 12, 1)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.winter, DateTime(2028, 2, 29)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.winter, DateTime(2028, 3, 1)),
        isFalse,
      );
    });

    test('크리스마스는 12월 1~25일', () {
      expect(
        LimitedRules.isOpen(LimitedPeriod.christmas, DateTime(2027, 12, 1)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(
          LimitedPeriod.christmas,
          DateTime(2027, 12, 25, 23),
        ),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.christmas, DateTime(2027, 12, 26)),
        isFalse,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.christmas, DateTime(2027, 11, 30)),
        isFalse,
      );
    });

    test('설날·추석은 그날 앞뒤 7일, 표에 없는 해는 안 열린다', () {
      // 2027년 설날 2월 7일, 추석 9월 15일
      expect(
        LimitedRules.isOpen(LimitedPeriod.seollal, DateTime(2027, 1, 31)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.seollal, DateTime(2027, 1, 30)),
        isFalse,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.seollal, DateTime(2027, 2, 14)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.seollal, DateTime(2027, 2, 15)),
        isFalse,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.chuseok, DateTime(2027, 9, 8)),
        isTrue,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.chuseok, DateTime(2027, 9, 23)),
        isFalse,
      );
      expect(
        LimitedRules.isOpen(LimitedPeriod.chuseok, DateTime(2040, 9, 15)),
        isFalse,
      );
    });

    test('열린 기간은 기념일 먼저', () {
      expect(LimitedRules.open(DateTime(2027, 12, 10)), [
        LimitedPeriod.christmas,
        LimitedPeriod.winter,
      ]);
      expect(LimitedRules.open(DateTime(2027, 2, 7)), [
        LimitedPeriod.seollal,
        LimitedPeriod.winter,
      ]);
    });

    test('설날·추석 표는 2026~2036년', () {
      for (var y = 2026; y <= 2036; y++) {
        expect(LimitedRules.seollal[y]?.year, y);
        expect(LimitedRules.chuseok[y]?.year, y);
      }
    });
  });

  group('한정 아이템', () {
    test('기간마다 소품 2개 + 액세서리 1개', () {
      for (final p in LimitedPeriod.values) {
        expect(
          shopItems.where((i) => i.limited == p && i.kind == ItemKind.prop),
          hasLength(2),
        );
        expect(limitedAccessories.where((a) => a.limited == p), hasLength(1));
      }
    });

    test('한정·교환소 소품은 테마 묶음에 나오지 않고, 소품 행동이 있다', () {
      final themed = {
        for (final (_, list) in itemsByTheme(ItemKind.prop))
          for (final i in list) i.id,
      };
      for (final i in shopItems) {
        if (i.limited != null || i.footprints != null) {
          expect(themed.contains(i.id), isFalse, reason: i.id);
          expect(PropPlayRules.actions.containsKey(i.id), isTrue, reason: i.id);
        }
      }
    });

    test('교환소 소품 3개는 발자국 20~30', () {
      expect(exchangeProps.map((i) => i.id), [
        'prop_star_lamp',
        'prop_paw_rug',
        'prop_pet_house',
      ]);
      for (final p in exchangeProps) {
        expect(exchangeCost(p.id), inInclusiveRange(20, 30));
      }
    });

    test('계절 테마는 모두 나오고, 지금 기간(봄)이 맨 앞', () {
      final order = seasonThemesOrdered(DateTime(2027, 4, 1));
      expect(order.first, LimitedPeriod.spring);
      expect(order.toSet(), LimitedPeriod.values.toSet());
      expect(seasonItems(LimitedPeriod.spring).map((i) => i.id), [
        'prop_tulips',
        'prop_picnic_mat',
      ]);
      // 크리스마스 기간에는 크리스마스·겨울이 앞
      expect(seasonThemesOrdered(DateTime(2027, 12, 10)).take(2).toSet(), {
        LimitedPeriod.christmas,
        LimitedPeriod.winter,
      });
      expect(limitedAccessoriesOpen(DateTime(2027, 4, 1)).map((a) => a.id), [
        'acc_sakura_pin',
      ]);
    });
  });

  test('액세서리 자리 표: 9종 × 3단계 × 12칸, 그림이 있는 액세서리는 모두 목록에 있다', () {
    for (final s in allSpecies) {
      for (final stage in [1, 2, 3]) {
        final cells = accessoryAnchors[s.id]?[stage];
        expect(cells, hasLength(12), reason: '${s.id} $stage');
        for (final a in cells!) {
          expect(a.hw, greaterThan(0));
        }
        // 자는 칸은 목 액세서리를 숨긴다
        expect(cells[8].nw, 0);
      }
    }
    for (final id in accessoryArtReady) {
      expect(accessoryById(id), isNotNull, reason: id);
    }
  });
}
