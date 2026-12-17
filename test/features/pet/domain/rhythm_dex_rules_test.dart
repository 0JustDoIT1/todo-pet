import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/behavior_rules.dart';
import 'package:todo_pet/features/pet/domain/dex_rules.dart';
import 'package:todo_pet/features/pet/domain/diary_rules.dart';
import 'package:todo_pet/features/pet/domain/life_time_rules.dart';
import 'package:todo_pet/features/pet/domain/prop_play_rules.dart';

/// 생활 리듬·좋아하는 놀이·도감·일기 시간대 줄 (PRD 3.26, Phase 5-3).
void main() {
  group('생활 리듬 맞추기', () {
    test('가장 많이 끝낸 시간대가 5개 이상이고 지금보다 많으면 바뀐다', () {
      expect(
        RhythmRules.adapt(
          completedHours: [8, 8, 9, 9, 7, 21],
          current: LifeTime.night,
        ),
        LifeTime.morning,
      );
    });

    test('5개보다 적거나, 지금 시간대이거나, 가장 많은 시간대가 둘이면 그대로', () {
      expect(
        RhythmRules.adapt(
          completedHours: [8, 8, 9, 9],
          current: LifeTime.night,
        ),
        isNull,
      );
      expect(
        RhythmRules.adapt(
          completedHours: [21, 21, 22, 22, 23],
          current: LifeTime.night,
        ),
        isNull,
      );
      expect(
        RhythmRules.adapt(
          completedHours: [8, 8, 8, 8, 8, 12, 12, 12, 12, 12],
          current: LifeTime.night,
        ),
        isNull,
      );
      expect(
        RhythmRules.adapt(completedHours: [], current: LifeTime.day),
        isNull,
      );
    });

    test('일주일(월~일)에 한 번까지', () {
      final wed = DateTime(2026, 12, 16);
      expect(RhythmRules.canChange(changedOn: null, today: wed), isTrue);
      expect(
        RhythmRules.canChange(changedOn: '2026-12-14', today: wed),
        isFalse,
      );
      expect(
        RhythmRules.canChange(changedOn: '2026-12-13', today: wed),
        isTrue,
      );
      expect(RhythmRules.typeLabel(LifeTime.morning), '아침형');
    });
  });

  group('좋아하는 놀이', () {
    test('계열마다 하나, 좋아하는 놀이는 1.5배 오래', () {
      expect(PropPlayRules.favorites.length, 9);
      expect(PropPlayRules.isFavorite('cat', PropAction.rest), isTrue);
      expect(
        PropPlayRules.durationFor('cat', PropAction.rest),
        PropPlayRules.durationMs(PropAction.rest) * 3 ~/ 2,
      );
      expect(
        PropPlayRules.durationFor('cat', PropAction.push),
        PropPlayRules.durationMs(PropAction.push),
      );
    });
  });

  group('새 펫 모션', () {
    test('여울·삐약·곰곰·도치도 상태별 모션 2개와 고유 모션이 있다', () {
      for (final id in ['fox', 'chick', 'bear', 'hedgehog']) {
        final table = BehaviorRules.moves[id]!;
        expect(table.length, BehaviorMood.values.length, reason: id);
        for (final list in table.values) {
          expect(list.length, 2, reason: id);
        }
        final special = BehaviorRules.specialMoves[id]!;
        expect(
          [
            for (var t = 0.0; t <= 1; t += 0.05)
              BehaviorRules.faceFor(id, special, t),
          ],
          contains(MoveFace.special),
          reason: id,
        );
      }
    });

    test('다른 계열이 고유 칸 모션을 하면 기본 칸으로', () {
      expect(
        BehaviorRules.faceFor('cat', PetMove.pounce, 0.6),
        isNot(MoveFace.special),
      );
    });
  });

  group('도감', () {
    test('모션 칸은 그 계열이 하는 모션만, 겹치지 않게', () {
      final moves = DexRules.movesOf('cat');
      expect(moves.toSet().length, moves.length);
      expect(moves, contains(PetMove.groom));
      expect(moves, isNot(contains(PetMove.shyShiver)));
      expect(DexRules.countsMove('cat', PetMove.peck), isFalse);
    });

    test('칸 수와 채운 수, 전체 비율', () {
      final empty = DexRules.page(const DexInput(speciesId: 'cat'));
      expect(empty.filled, 0);
      expect(empty.total, 3 + 3 + DexRules.movesOf('cat').length + 3 + 2);

      final full = DexRules.page(
        DexInput(
          speciesId: 'cat',
          adopted: true,
          maxStage: 3,
          skinsOwned: 3,
          seenMoves: {for (final m in DexRules.movesOf('cat')) m.name},
          foodKnown: true,
          roomKnown: true,
          categoryKnown: true,
          bestAffection: 2500,
        ),
      );
      expect(full.filled, full.total);
      expect(DexRules.percent([full]), 100);
      expect(DexRules.percent([full, empty]), 50);
      expect(DexRules.percent(const []), 0);

      final bestie = DexRules.page(
        const DexInput(speciesId: 'cat', adopted: true, bestAffection: 500),
      );
      expect(bestie.bestie, isTrue);
      expect(bestie.lifelong, isFalse);

      // 취향 칸은 먹이·방·할 일 자리마다
      final room = DexRules.page(
        const DexInput(speciesId: 'cat', adopted: true, roomKnown: true),
      );
      expect(room.tastes, [false, true, false]);
      expect(room.tastesKnown, 1);
    });
  });

  group('일기', () {
    test('생활 리듬이 바뀐 날과 시간대에 많이 한 날', () {
      final lines = DiaryRules.lines(
        const DiaryDayInput(
          date: '2026-12-16',
          rhythmTypeName: '아침형',
          completed: 3,
          lifeTimeName: '아침',
        ),
      );
      expect(lines, [
        '요즘 같이 지내다 보니 나도 아침형이 됐어!',
        '오늘 할 일 3개를 같이 끝냈어!',
        '오늘 아침에 같이 할 일을 많이 했어!',
      ]);
      final day = DiaryRules.days([
        const DiaryDayInput(
          date: '2026-12-16',
          completed: 3,
          lifeTimeName: '밤',
        ),
      ]).single;
      expect(day.special, isFalse);
    });
  });
}
