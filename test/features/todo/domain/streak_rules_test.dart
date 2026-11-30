import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/points/domain/point_rules.dart';
import 'package:todo_pet/features/todo/domain/streak_rules.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';

const done = OccurrenceStatus.completed;
const absent = OccurrenceStatus.absent;
const canceled = OccurrenceStatus.canceled;

DayRecord r(String date, OccurrenceStatus status) =>
    (date: date, status: status);

void main() {
  const today = '2026-11-30'; // 월요일

  group('습관 스트릭', () {
    test('최근부터 연속 완료한 회차만 센다', () {
      final records = [
        r('2026-11-25', done),
        r('2026-11-26', absent),
        r('2026-11-27', done),
        r('2026-11-28', done),
        r('2026-11-29', done),
      ];
      expect(StreakRules.habitStreak(records, today: today), 3);
    });

    test('오늘 아직 안 했으면 어제까지로 센다', () {
      final records = [r('2026-11-28', done), r('2026-11-29', done)];
      expect(StreakRules.habitStreak(records, today: today), 2);
    });

    test('오늘 완료하면 오늘도 포함한다', () {
      final records = [r('2026-11-29', done), r(today, done)];
      expect(StreakRules.habitStreak(records, today: today), 2);
    });

    test('오늘 취소한 회차는 끊지 않고 건너뛴다', () {
      final records = [r('2026-11-29', done), r(today, canceled)];
      expect(StreakRules.habitStreak(records, today: today), 1);
    });

    test('기록이 없는 날(해당 없는 요일)은 건너뛴다', () {
      // 월·수·금 습관: 사이 요일은 기록이 없다.
      final records = [
        r('2026-11-24', done),
        r('2026-11-26', done),
        r('2026-11-28', done),
      ];
      expect(StreakRules.habitStreak(records, today: today), 3);
    });

    test('최장 스트릭', () {
      final records = [
        r('2026-11-20', done),
        r('2026-11-21', done),
        r('2026-11-22', done),
        r('2026-11-23', absent),
        r('2026-11-24', done),
      ];
      expect(StreakRules.longestStreak(records), 3);
    });
  });

  group('출석 스트릭', () {
    test('반복 할일을 하나라도 완료한 날이 이어진 일수', () {
      final records = [
        r('2026-11-27', done),
        r('2026-11-28', absent),
        r('2026-11-28', done), // 같은 날 다른 습관은 완료
        r('2026-11-29', done),
      ];
      expect(StreakRules.attendanceStreak(records, today: today), 3);
    });

    test('하나도 완료하지 않은 날에서 끊긴다', () {
      final records = [
        r('2026-11-27', done),
        r('2026-11-28', absent),
        r('2026-11-29', done),
      ];
      expect(StreakRules.attendanceStreak(records, today: today), 1);
    });

    test('기록이 없는 날은 끊지도 늘리지도 않는다', () {
      final records = [r('2026-11-26', done), r('2026-11-29', done)];
      expect(StreakRules.attendanceStreak(records, today: today), 2);
    });

    test('오늘 아직 안 했으면 어제까지, 완료하면 오늘 포함', () {
      final records = [r('2026-11-29', done)];
      expect(StreakRules.attendanceStreak(records, today: today), 1);
      expect(
        StreakRules.attendanceStreak([
          ...records,
          r(today, done),
        ], today: today),
        2,
      );
    });
  });

  group('스트릭 보너스 (기획서 2.4)', () {
    test('3·7·30 이상에서 10·25·50%', () {
      expect(StreakRules.bonusPercent(2), 0);
      expect(StreakRules.bonusPercent(3), 10);
      expect(StreakRules.bonusPercent(7), 25);
      expect(StreakRules.bonusPercent(30), 50);
    });

    test('보너스는 내림한다', () {
      expect(StreakRules.withBonus(5, 3), 5); // 0.5 → 0
      expect(StreakRules.withBonus(10, 3), 11);
      expect(StreakRules.withBonus(10, 7), 12); // 2.5 → 2
      expect(StreakRules.withBonus(20, 30), 30);
    });

    test('보너스를 더한 값도 일일 상한에 포함한다', () {
      expect(
        PointRules.completionGrant(
          difficulty: Difficulty.high,
          todayEarned: 0,
          habitStreak: 30,
        ),
        30,
      );
      expect(
        PointRules.completionGrant(
          difficulty: Difficulty.high,
          todayEarned: 80,
          habitStreak: 30,
        ),
        20,
      );
    });
  });

  group('달성률·하루 상태', () {
    test('달성률 = 완료 / (완료 + 결석), 기록이 없으면 null', () {
      expect(
        StreakRules.achievementRate([
          r('2026-11-01', done),
          r('2026-11-02', done),
          r('2026-11-03', absent),
          r('2026-11-04', canceled),
        ]),
        66,
      );
      expect(StreakRules.achievementRate([]), isNull);
    });

    HabitDayStatus status(String date, OccurrenceStatus? record) =>
        StreakRules.dayStatus(
          date: date,
          today: today,
          record: record,
          repeatWeekdays: 1, // 월요일만
          startDate: '2026-11-01',
        );

    test('지난 날은 기록만으로 판단한다', () {
      expect(status('2026-11-23', done), HabitDayStatus.completed);
      expect(status('2026-11-23', absent), HabitDayStatus.absent);
      // 반복 요일이어도 기록이 없으면 해당 없음
      expect(status('2026-11-23', null), HabitDayStatus.none);
    });

    test('오늘은 해당하면 예정 중(pending), 앞으로는 예정(scheduled)', () {
      expect(status(today, null), HabitDayStatus.pending);
      expect(status(today, done), HabitDayStatus.completed);
      expect(status('2026-12-07', null), HabitDayStatus.scheduled);
      expect(status('2026-12-08', null), HabitDayStatus.none);
    });
  });
}
