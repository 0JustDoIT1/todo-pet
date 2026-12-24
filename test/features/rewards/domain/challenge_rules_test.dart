import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/date/date_key.dart';
import 'package:todo_pet/features/pet/domain/life_time_rules.dart';
import 'package:todo_pet/features/rewards/domain/challenge_rules.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';

/// 주간 도전 (PRD 3.29).
void main() {
  ChallengeDone done(
    String date, {
    int hour = 12,
    TodoType type = TodoType.oneTime,
    Difficulty difficulty = Difficulty.mid,
    String? category,
  }) => (
    date: date,
    hour: hour,
    type: type,
    difficulty: difficulty,
    categoryId: category,
  );

  test('한 주에 서로 다른 종류 3개, 같은 주는 늘 같은 도전', () {
    for (var w = 0; w < 30; w++) {
      final week = addDays('2026-12-14', 7 * w);
      final a = ChallengeRules.forWeek(week);
      expect(a, hasLength(3));
      expect({for (final c in a) c.kind}, hasLength(3));
      final b = ChallengeRules.forWeek(week);
      expect(
        [for (final c in b) (c.kind, c.categoryId)],
        [for (final c in a) (c.kind, c.categoryId)],
      );
      for (final c in a) {
        if (c.kind == ChallengeKind.category) {
          expect(c.categoryId, isNotNull);
          expect(c.categoryId, isNot('etc'));
        }
      }
    }
  });

  test('주마다 도전이 바뀐다', () {
    final weeks = {
      for (var w = 0; w < 10; w++)
        ChallengeRules.forWeek(
          addDays('2026-12-14', 7 * w),
        ).map((c) => c.kind.name).join(','),
    };
    expect(weeks.length, greaterThan(1));
  });

  test('종류마다 진행 계산', () {
    const life = LifeTime.morning;
    int p(ChallengeKind k, List<ChallengeDone> d, {String? cat}) =>
        ChallengeRules.progress(
          WeeklyChallenge(k, categoryId: cat),
          d,
          lifeTime: life,
        );

    expect(
      p(ChallengeKind.category, [
        done('2026-12-14', category: 'health'),
        done('2026-12-15', category: 'health'),
        done('2026-12-15', category: 'work'),
      ], cat: 'health'),
      2,
    );
    expect(
      p(ChallengeKind.habit, [
        done('2026-12-14', type: TodoType.repeat),
        done('2026-12-14'),
      ]),
      1,
    );
    // 3개 이상 끝낸 날만 센다
    expect(
      p(ChallengeKind.busyDays, [
        for (var i = 0; i < 3; i++) done('2026-12-14'),
        for (var i = 0; i < 2; i++) done('2026-12-15'),
        for (var i = 0; i < 4; i++) done('2026-12-16'),
      ]),
      2,
    );
    expect(
      p(ChallengeKind.checklist, [
        done('2026-12-14', type: TodoType.checklist),
      ]),
      1,
    );
    expect(
      p(ChallengeKind.hard, [
        done('2026-12-14', difficulty: Difficulty.high),
        done('2026-12-14', difficulty: Difficulty.low),
      ]),
      1,
    );
    // 아침 07~10시
    expect(
      p(ChallengeKind.lifeTime, [
        done('2026-12-14', hour: 7),
        done('2026-12-14', hour: 9),
        done('2026-12-14', hour: 10),
      ]),
      2,
    );
    // 끝낸 날 수
    expect(
      p(ChallengeKind.everyDay, [
        done('2026-12-14'),
        done('2026-12-14'),
        done('2026-12-16'),
      ]),
      2,
    );
    // 12-19 토, 12-20 일
    expect(
      p(ChallengeKind.weekend, [
        done('2026-12-18'),
        done('2026-12-19'),
        done('2026-12-20'),
      ]),
      2,
    );
  });

  test('문장', () {
    expect(
      const WeeklyChallenge(
        ChallengeKind.category,
        categoryId: 'health',
      ).label(),
      '운동/건강 할 일 3번',
    );
    expect(
      const WeeklyChallenge(
        ChallengeKind.lifeTime,
      ).label(lifeTime: LifeTime.night),
      '밤에 할 일 3개',
    );
  });
}
