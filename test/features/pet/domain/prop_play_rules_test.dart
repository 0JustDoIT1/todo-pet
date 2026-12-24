import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/pet_expression_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_rules.dart';
import 'package:todo_pet/features/pet/domain/prop_play_rules.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

void main() {
  test('소품마다 행동이 하나씩 있다 (PRD 3.15)', () {
    for (final item in shopItems.where((i) => i.kind == ItemKind.prop)) {
      expect(PropPlayRules.actionFor(item.id), isNotNull, reason: item.id);
    }
    expect(PropPlayRules.actionFor('prop_cushion'), PropAction.rest);
    expect(PropPlayRules.actionFor('없는 소품'), isNull);
  });

  test('배고프거나 우울하면 소품에 가지 않는다', () {
    expect(PropPlayRules.canPlay(PetExpression.neutral), isTrue);
    expect(PropPlayRules.canPlay(PetExpression.happy), isTrue);
    expect(PropPlayRules.canPlay(PetExpression.hungry), isFalse);
    expect(PropPlayRules.canPlay(PetExpression.sad), isFalse);
  });

  test('감정 아이콘: 방석 Zzz·화분 ?·공 음표·조명 하트, 1단계 화분은 음표', () {
    expect(PropPlayRules.emoteFor(PropAction.rest, 1), Emote.sleep);
    expect(PropPlayRules.emoteFor(PropAction.sniff, 2), Emote.question);
    expect(PropPlayRules.emoteFor(PropAction.sniff, 1), Emote.note);
    expect(PropPlayRules.emoteFor(PropAction.push, 1), Emote.note);
    expect(PropPlayRules.emoteFor(PropAction.cozy, 3), Emote.heart);
  });

  test('Phase 6 행동 9가지: 모두 쓰이고 시간·아이콘이 있다 (PRD 3.32)', () {
    final used = PropPlayRules.actions.values.toSet();
    expect(used, containsAll(PropAction.values));
    expect(PropPlayRules.actionFor('prop_slide'), PropAction.climb);
    expect(PropPlayRules.actionFor('prop_tent'), PropAction.hide);
    expect(PropPlayRules.actionFor('prop_books'), PropAction.lookUp);
    expect(PropPlayRules.actionFor('prop_campfire'), PropAction.warm);
    expect(PropPlayRules.actionFor('prop_swim_ring'), PropAction.splash);
    for (final a in PropAction.values) {
      expect(PropPlayRules.durationMs(a), greaterThan(0));
    }
    expect(PropPlayRules.emoteFor(PropAction.warm, 1), Emote.sleep);
    expect(PropPlayRules.emoteFor(PropAction.climb, 1), Emote.note);
    expect(PropPlayRules.emoteFor(PropAction.hide, 1), Emote.note);
    expect(PropPlayRules.emoteFor(PropAction.lookUp, 2), Emote.question);
  });

  test('함께 움직이는 소품은 행동이 있는 소품이다', () {
    for (final id in PropPlayRules.motions.keys) {
      expect(PropPlayRules.actionFor(id), isNotNull, reason: id);
      expect(shopItemById(id), isNotNull, reason: id);
    }
    expect(PropPlayRules.motionFor('prop_ball'), PropMotion.roll);
    expect(PropPlayRules.motionFor('prop_musicbox'), PropMotion.wobble);
    expect(PropPlayRules.motionFor('prop_cushion'), isNull);
  });

  test('전용 자리: 쉬기·올라앉기·숨기 소품만', () {
    expect(PetBedRules.canBeBed('prop_cushion'), isTrue);
    expect(PetBedRules.canBeBed('prop_beanbag'), isTrue);
    expect(PetBedRules.canBeBed('prop_tent'), isTrue);
    expect(PetBedRules.canBeBed('prop_plant'), isFalse);
    expect(PetBedRules.canBeBed('prop_campfire'), isFalse);
  });
}
