import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/pet_expression_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_rules.dart';

void main() {
  group('감정 아이콘 (PRD 3.5)', () {
    test('단계가 오를수록 쓸 수 있는 아이콘이 늘어난다', () {
      expect(PetExpressionRules.available(1), {
        Emote.heart,
        Emote.note,
        Emote.food,
        Emote.sleep,
      });
      expect(
        PetExpressionRules.available(2),
        containsAll([Emote.exclaim, Emote.question]),
      );
      expect(PetExpressionRules.available(2), isNot(contains(Emote.sparkle)));
      expect(PetExpressionRules.available(3).length, 8);
    });

    test('좋아하는 먹이는 단계와 상관없이 큰 하트 (PRD 3.12)', () {
      for (final stage in [1, 2, 3]) {
        expect(
          PetExpressionRules.emoteFor(EmoteTrigger.fedFavorite, stage: stage),
          Emote.bigHeart,
        );
      }
    });

    test('간식은 음표, 특별은 큰 하트 (PRD 3.31)', () {
      for (final stage in [1, 2, 3]) {
        expect(
          PetExpressionRules.emoteFor(EmoteTrigger.fedSnack, stage: stage),
          Emote.note,
        );
        expect(
          PetExpressionRules.emoteFor(EmoteTrigger.fedSpecial, stage: stage),
          Emote.bigHeart,
        );
      }
    });

    test('탭·먹이는 하트, 3단계는 큰 하트. 수치가 안 오르는 탭도 하트', () {
      expect(
        PetExpressionRules.emoteFor(EmoteTrigger.tapGain, stage: 1),
        Emote.heart,
      );
      expect(
        PetExpressionRules.emoteFor(EmoteTrigger.fed, stage: 3),
        Emote.bigHeart,
      );
      expect(
        PetExpressionRules.emoteFor(EmoteTrigger.tapNoGain, stage: 2),
        Emote.heart,
      );
    });

    test('성장: 2단계 !, 3단계 반짝임', () {
      expect(
        PetExpressionRules.emoteFor(EmoteTrigger.grewUp, stage: 2),
        Emote.exclaim,
      );
      expect(
        PetExpressionRules.emoteFor(EmoteTrigger.grewUp, stage: 3),
        Emote.sparkle,
      );
    });

    test('가만히 있을 때: 배고프면 밥그릇, 밤이면 Zzz, 그 외는 단계 후보 안에서', () {
      expect(
        PetExpressionRules.emoteFor(
          EmoteTrigger.idle,
          stage: 1,
          hungry: true,
          night: true,
        ),
        Emote.food,
      );
      expect(
        PetExpressionRules.emoteFor(EmoteTrigger.idle, stage: 1, night: true),
        Emote.sleep,
      );
      for (var stage = 1; stage <= 3; stage++) {
        for (var roll = 0; roll < 6; roll++) {
          final e = PetExpressionRules.emoteFor(
            EmoteTrigger.idle,
            stage: stage,
            roll: roll,
          );
          expect(PetExpressionRules.available(stage), contains(e));
        }
      }
    });

    test('밤은 19시~05시 (졸림 행동·밤 배경과 같음)', () {
      expect(PetExpressionRules.isNight(19), isTrue);
      expect(PetExpressionRules.isNight(4), isTrue);
      expect(PetExpressionRules.isNight(5), isFalse);
      expect(PetExpressionRules.isNight(18), isFalse);
    });
  });

  test('단계가 오를수록 크고 빠르며, 3단계만 점프·빙글', () {
    final m1 = PetExpressionRules.motion(1);
    final m2 = PetExpressionRules.motion(2);
    final m3 = PetExpressionRules.motion(3);
    expect([m1.size, m2.size, m3.size], [80, 96, 112]);
    expect(m1.speed < m2.speed && m2.speed < m3.speed, isTrue);
    expect([m1.tricks, m2.tricks, m3.tricks], [false, false, true]);
  });

  test('배고프면 멈추고, 우울하면 느리고 짧게 걷는다 (크기는 단계대로)', () {
    final normal = PetExpressionRules.motionFor(3, PetExpression.neutral);
    final hungry = PetExpressionRules.motionFor(3, PetExpression.hungry);
    final sad = PetExpressionRules.motionFor(3, PetExpression.sad);
    expect(normal.roams, isTrue);
    expect(hungry.roams, isFalse);
    expect(sad.roams, isTrue);
    expect(sad.speed < normal.speed, isTrue);
    expect(sad.maxStep < normal.maxStep, isTrue);
    expect(sad.pauseMinMs > normal.pauseMinMs, isTrue);
    expect([hungry.tricks, sad.tricks], [false, false]);
    expect([hungry.size, sad.size], [normal.size, normal.size]);
  });
}
