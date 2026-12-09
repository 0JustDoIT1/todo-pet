import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/behavior_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_expression_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_rules.dart';
import 'package:todo_pet/features/pet/domain/species.dart';

void main() {
  test('모든 펫이 상태마다 서로 다른 모션 2개를 갖는다', () {
    for (final s in allSpecies) {
      for (final mood in BehaviorMood.values) {
        final list = BehaviorRules.movesFor(s.id, mood);
        expect(list, hasLength(2), reason: '${s.id} $mood');
        expect(list.toSet(), hasLength(2), reason: '${s.id} $mood');
      }
    }
  });

  group('idleMood', () {
    BehaviorMood? mood(
      int value, {
      PetExpression e = PetExpression.neutral,
      bool night = false,
      int stage = 2,
    }) => BehaviorRules.idleMood(
      expression: e,
      moodValue: value,
      isNight: night,
      stage: stage,
    );

    test('기분 80 이상은 신남, 50~79는 차분, 49 이하는 없음', () {
      expect(mood(80), BehaviorMood.excited);
      expect(mood(79), BehaviorMood.calm);
      expect(mood(50), BehaviorMood.calm);
      expect(mood(49), isNull);
    });

    test('밤에는 기분과 상관없이 졸림', () {
      expect(mood(90, night: true), BehaviorMood.sleepy);
      expect(mood(40, night: true), BehaviorMood.sleepy);
    });

    test('배고프거나 우울하면 새 모션이 없다', () {
      expect(mood(90, e: PetExpression.hungry), isNull);
      expect(mood(90, e: PetExpression.sad, night: true), isNull);
    });

    test('1단계는 신남이 열리지 않아 차분으로', () {
      expect(mood(90, stage: 1), BehaviorMood.calm);
      expect(BehaviorRules.unlocked(BehaviorMood.celebrate, 1), isFalse);
      expect(BehaviorRules.unlocked(BehaviorMood.full, 1), isTrue);
      expect(BehaviorRules.unlocked(BehaviorMood.celebrate, 2), isTrue);
    });
  });

  test('확률: 3단계 1.5배, 활발 1.4배, 0.9를 넘지 않음', () {
    expect(
      BehaviorRules.chance(mood: BehaviorMood.excited, stage: 2),
      closeTo(0.25, 1e-9),
    );
    expect(
      BehaviorRules.chance(mood: BehaviorMood.excited, stage: 3),
      closeTo(0.375, 1e-9),
    );
    expect(
      BehaviorRules.chance(
        mood: BehaviorMood.calm,
        stage: 3,
        personality: Personality.active,
      ),
      closeTo(0.315, 1e-9),
    );
    expect(
      BehaviorRules.chance(
        mood: BehaviorMood.full,
        stage: 3,
        personality: Personality.active,
      ),
      0.9,
    );
  });

  test('성격 id를 읽고, 모르는 값은 null', () {
    expect(Personality.byId('shy'), Personality.shy);
    expect(Personality.byId(null), isNull);
    expect(Personality.byId('brave'), isNull);
    final picked = {
      for (var i = 0; i < 50; i++) BehaviorRules.pickPersonality(Random(i)),
    };
    expect(picked, Personality.values.toSet());
  });

  test('성격별 속도·쉬는 시간 배율', () {
    expect(BehaviorRules.speedFactor(Personality.active), 1.25);
    expect(BehaviorRules.speedFactor(Personality.calm), 0.75);
    expect(BehaviorRules.speedFactor(null), 1.0);
    expect(BehaviorRules.pauseFactor(Personality.calm), 1.4);
  });

  test('모든 모션은 시작과 끝에 원래 자리·크기로 돌아온다', () {
    for (final m in PetMove.values) {
      for (final t in [0.0, 1.0]) {
        final p = BehaviorRules.pose(m, t);
        expect(p.dx, closeTo(0, 1e-6), reason: '$m dx@$t');
        expect(p.dy, closeTo(0, 1e-6), reason: '$m dy@$t');
        expect(p.scaleX, closeTo(1, 1e-6), reason: '$m sx@$t');
        expect(p.scaleY, closeTo(1, 1e-6), reason: '$m sy@$t');
        // 한 바퀴 이상 도는 모션도 끝나면 정면 (2π의 배수)
        final turns = p.angle / (2 * pi);
        expect(turns, closeTo(turns.roundToDouble(), 1e-6), reason: '$m');
        expect(p.flip, isFalse, reason: '$m flip@$t');
      }
      expect(BehaviorRules.durationMs(m), greaterThan(0));
    }
  });

  test('감정 아이콘: 단계에 없는 아이콘은 쓰지 않는다', () {
    expect(BehaviorRules.emoteFor(BehaviorMood.sleepy, 1), Emote.sleep);
    expect(BehaviorRules.emoteFor(BehaviorMood.celebrate, 2), Emote.heart);
    expect(BehaviorRules.emoteFor(BehaviorMood.celebrate, 3), Emote.sparkle);
    expect(BehaviorRules.emoteFor(BehaviorMood.calm, 3), isNull);
  });
  group('모션 시트 칸', () {
    test('계열마다 고유 칸 모션이 그 펫 모션 목록에 있고, 가운데에서 고유 칸을 쓴다', () {
      for (final s in allSpecies) {
        final move = BehaviorRules.specialMoves[s.id]!;
        final all = BehaviorMood.values.expand(
          (m) => BehaviorRules.movesFor(s.id, m),
        );
        expect(all, contains(move), reason: s.id);
        expect(
          BehaviorRules.faceFor(s.id, move, 0.5),
          MoveFace.special,
          reason: s.id,
        );
      }
    });

    test('다른 계열의 고유 모션은 고유 칸 대신 기본 칸', () {
      // 햄찌의 코 씰룩은 토리 그림(두 발로 서기)을 쓰지 않는다
      expect(
        BehaviorRules.faceFor('hamster', PetMove.noseTwitch, 0.5),
        MoveFace.neutral,
      );
      expect(
        BehaviorRules.faceFor('rabbit', PetMove.noseTwitch, 0.5),
        MoveFace.special,
      );
    });

    test('잠·기지개·점프 칸을 쓰는 순간', () {
      expect(BehaviorRules.pose(PetMove.curl, 0.5).face, MoveFace.sleep);
      expect(BehaviorRules.pose(PetMove.doze, 0.2).face, MoveFace.blink);
      expect(BehaviorRules.pose(PetMove.doze, 0.7).face, MoveFace.sleep);
      expect(BehaviorRules.pose(PetMove.stretch, 0.5).face, MoveFace.stretch);
      expect(BehaviorRules.pose(PetMove.highJump, 0.4).face, MoveFace.air);
      // 착지할 때는 기쁨 칸
      expect(BehaviorRules.pose(PetMove.highJump, 0.9).face, MoveFace.happy);
    });

    test('모션 시트가 없으면 기본 시트 칸으로', () {
      expect(BehaviorRules.withoutMoveArt(MoveFace.sleep), MoveFace.blink);
      expect(BehaviorRules.withoutMoveArt(MoveFace.stretch), MoveFace.blink);
      expect(BehaviorRules.withoutMoveArt(MoveFace.air), MoveFace.happy);
      expect(BehaviorRules.withoutMoveArt(MoveFace.special), MoveFace.happy);
      expect(BehaviorRules.withoutMoveArt(MoveFace.walk), MoveFace.walk);
    });
  });
}
