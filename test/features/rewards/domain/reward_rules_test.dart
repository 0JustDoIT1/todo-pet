import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/rewards/domain/achievement_rules.dart';
import 'package:todo_pet/features/rewards/domain/mission_rules.dart';
import 'package:todo_pet/features/rewards/domain/weekly_goal_rules.dart';

/// 주간 목표·업적·시작 미션 규칙 (PRD 3.23·3.24).
void main() {
  group('주간 목표', () {
    test('주는 월요일에 시작하고 일요일에 끝난다', () {
      expect(WeeklyGoalRules.weekStart('2026-12-16'), '2026-12-14'); // 수
      expect(WeeklyGoalRules.weekStart('2026-12-14'), '2026-12-14'); // 월
      expect(WeeklyGoalRules.weekStart('2026-12-20'), '2026-12-14'); // 일
      expect(WeeklyGoalRules.weekEnd('2026-12-14'), '2026-12-20');
    });

    test('목표: 처음이면 7, 지난 주 평균 × 1.1 반올림, 5~35, 최근 4주만', () {
      expect(WeeklyGoalRules.initialTarget([]), 7);
      expect(WeeklyGoalRules.initialTarget([10]), 11);
      expect(WeeklyGoalRules.initialTarget([10, 20]), 17); // 15 × 1.1 = 16.5
      expect(WeeklyGoalRules.initialTarget([0, 0]), 5);
      expect(WeeklyGoalRules.initialTarget([50, 50]), 35);
      expect(WeeklyGoalRules.initialTarget([10, 10, 10, 10, 100]), 11);
    });

    test('직접 바꾸기는 주에 한 번, 5~35 안으로', () {
      expect(WeeklyGoalRules.canAdjust(adjusted: false), isTrue);
      expect(WeeklyGoalRules.canAdjust(adjusted: true), isFalse);
      expect(WeeklyGoalRules.clamp(2), 5);
      expect(WeeklyGoalRules.clamp(40), 35);
    });

    test('연속 달성: 이번 주를 못 했으면 지난 주부터 센다', () {
      const weeks = {'2026-12-14', '2026-12-07', '2026-11-30', '2026-11-16'};
      expect(WeeklyGoalRules.achievedStreak(weeks, '2026-12-14'), 3);
      expect(WeeklyGoalRules.achievedStreak(weeks, '2026-12-21'), 3);
      expect(WeeklyGoalRules.achievedStreak(weeks, '2026-12-28'), 0);
    });
  });

  group('업적', () {
    test('24개, 키가 겹치지 않고 칭호도 겹치지 않는다', () {
      expect(AchievementRules.all, hasLength(24));
      expect({for (final a in AchievementRules.all) a.key}, hasLength(24));
      expect({for (final a in AchievementRules.all) a.title}, hasLength(24));
      expect(AchievementRules.byKey('ach:done_100')!.footprints, 2);
      expect(AchievementRules.byKey('ach:nope'), isNull);
    });

    test('기준을 넘은 것 중 아직 안 받은 것만 고른다', () {
      const stats = AchievementStats(
        totalCompleted: 55,
        attendanceStreak: 7,
        categoryCompleted: {'health': 50, 'work': 49},
        weeklyStreak: 4,
        bondedPets: 1,
      );
      final reached = AchievementRules.newlyReached(stats, {'ach:done_10'});
      expect(
        [for (final a in reached) a.id],
        ['done_50', 'streak_7', 'cat_health', 'weekly_4', 'bond_1'],
      );
    });
  });

  group('시작 미션', () {
    const none = MissionStats(
      todosCreated: 0,
      totalCompleted: 0,
      fed: false,
      decorated: false,
      habitCreated: false,
      attendanceStreak: 0,
    );

    test('처음에는 할 일 3개 만들기부터, 다 하면 다음 미션 없음', () {
      expect(MissionRules.next({}), StartMission.createTodos);
      expect(
        MissionRules.next({StartMission.createTodos.key}),
        StartMission.firstDone,
      );
      expect(
        MissionRules.next({for (final m in StartMission.values) m.key}),
        isNull,
      );
      expect(MissionRules.newlyDone(none, {}), isEmpty);
    });

    test('조건을 채운 미션을 순서와 상관없이 고른다', () {
      const stats = MissionStats(
        todosCreated: 3,
        totalCompleted: 0,
        fed: true,
        decorated: true,
        habitCreated: false,
        attendanceStreak: 3,
      );
      expect(MissionRules.newlyDone(stats, {StartMission.feed.key}), [
        StartMission.createTodos,
        StartMission.decorate,
        StartMission.attend3,
      ]);
    });
  });
}
