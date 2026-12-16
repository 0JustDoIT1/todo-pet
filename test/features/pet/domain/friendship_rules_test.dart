import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/life_time_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_expression_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_rules.dart';

/// Phase 5 애정도·우정 레벨 (PRD 3.3·3.7), 생활 시간대 (3.26), 완료 반응 아이콘 (3.22).
void main() {
  group('우정 레벨', () {
    test('단짝(500) 뒤 200마다 하나, 2,500에서 Lv 10이 끝', () {
      expect(PetRules.friendshipLevel(499), 0);
      expect(PetRules.friendshipLevel(500), 0);
      expect(PetRules.friendshipLevel(699), 0);
      expect(PetRules.friendshipLevel(700), 1);
      expect(PetRules.friendshipLevel(2499), 9);
      expect(PetRules.friendshipLevel(2500), 10);
      expect(PetRules.friendshipLevel(9999), 10);
    });

    test('게이지 목표: 단짝 뒤에는 다음 우정 레벨, Lv 10이면 없음', () {
      expect(PetRules.nextAffectionGoal(stage: 3, affection: 500), 700);
      expect(PetRules.nextAffectionGoal(stage: 3, affection: 2300), 2500);
      expect(PetRules.nextAffectionGoal(stage: 3, affection: 2500), isNull);
    });
  });

  group('하루 상한', () {
    test('남은 만큼만 오르고, 다 찼으면 0', () {
      expect(PetRules.cappedGain(2, usedToday: 0, limit: 10), 2);
      expect(PetRules.cappedGain(15, usedToday: 10, limit: 20), 10);
      expect(PetRules.cappedGain(5, usedToday: 20, limit: 20), 0);
    });

    test('날짜가 오늘이 아니면 오늘 합계는 0', () {
      expect(
        PetRules.usedToday(date: '2026-12-14', sum: 8, today: '2026-12-15'),
        0,
      );
      expect(
        PetRules.usedToday(date: '2026-12-15', sum: 8, today: '2026-12-15'),
        8,
      );
      expect(PetRules.usedToday(date: null, sum: 0, today: '2026-12-15'), 0);
    });
  });

  group('생활 시간대', () {
    test('체감 시각 그대로 여섯 구간', () {
      expect(LifeTimeRules.at(5), LifeTime.earlyMorning);
      expect(LifeTimeRules.at(7), LifeTime.morning);
      expect(LifeTimeRules.at(10), LifeTime.day);
      expect(LifeTimeRules.at(17), LifeTime.evening);
      expect(LifeTimeRules.at(20), LifeTime.night);
      expect(LifeTimeRules.at(23), LifeTime.night);
      expect(LifeTimeRules.at(0), LifeTime.dawn);
      expect(LifeTimeRules.at(4), LifeTime.dawn);
    });

    test('저장값이 없으면 계열 처음 시간대', () {
      expect(LifeTimeRules.of(speciesId: 'cat'), LifeTime.night);
      expect(LifeTimeRules.of(speciesId: 'dog'), LifeTime.morning);
      expect(LifeTimeRules.of(speciesId: 'chick'), LifeTime.earlyMorning);
      expect(LifeTimeRules.of(speciesId: 'hedgehog'), LifeTime.dawn);
      expect(
        LifeTimeRules.of(speciesId: 'cat', stored: 'morning'),
        LifeTime.morning,
      );
      expect(
        LifeTimeRules.of(speciesId: 'cat', stored: 'oops'),
        LifeTime.night,
      );
    });
  });

  test('완료 반응: 1개는 하트, 많이·시간대는 3단계부터 반짝임', () {
    expect(
      PetExpressionRules.emoteFor(EmoteTrigger.completed, stage: 1),
      Emote.heart,
    );
    expect(
      PetExpressionRules.emoteFor(EmoteTrigger.completedBig, stage: 2),
      Emote.heart,
    );
    expect(
      PetExpressionRules.emoteFor(EmoteTrigger.completedBig, stage: 3),
      Emote.sparkle,
    );
  });
}
