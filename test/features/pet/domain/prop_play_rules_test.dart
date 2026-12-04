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
}
