import '../../../core/date/date_key.dart';
import 'todo_enums.dart';
import 'todo_rules.dart';

/// 반복 할일(습관)의 하루 회차 기록.
typedef DayRecord = ({String date, OccurrenceStatus status});

/// 잔디·달력 한 칸의 상태 (PRD 3.6).
enum HabitDayStatus {
  /// 완료
  completed,

  /// 결석
  absent,

  /// 결석했지만 프리즈로 출석 스트릭을 지킨 날
  frozen,

  /// 오늘 해야 하는데 아직 안 함
  pending,

  /// 앞으로 해당하는 날
  scheduled,

  /// 해당 없음(반복 요일이 아니거나 기록이 없는 지난 날)
  none,
}

/// 습관·스트릭 규칙 (PRD 3.6). 순수 함수만 둔다. 날짜는 'yyyy-MM-dd'.
///
/// 지난 날은 회차 기록으로만 판단한다(반복 요일을 바꿔도 지난 기록이 그대로 보이게).
/// 오늘 아직 완료하지 않았으면 오늘은 건너뛰고 어제까지로 센다.
abstract final class StreakRules {
  /// 스트릭 보너스 비율(%): 3 이상 10, 7 이상 25, 30 이상 50.
  static int bonusPercent(int streak) => switch (streak) {
    >= 30 => 50,
    >= 7 => 25,
    >= 3 => 10,
    _ => 0,
  };

  /// 기본 포인트에 스트릭 보너스를 더한 값(보너스는 내림).
  static int withBonus(int base, int streak) =>
      base + base * bonusPercent(streak) ~/ 100;

  /// 습관 스트릭: 가장 최근 기록부터 연속으로 완료한 회차 수.
  /// 기록이 없는 날(해당 없는 요일)은 건너뛴다.
  static int habitStreak(Iterable<DayRecord> records, {required String today}) {
    var streak = 0;
    for (final r in _recentFirst(records, today)) {
      if (r.status != OccurrenceStatus.completed) break;
      streak++;
    }
    return streak;
  }

  /// 최장 습관 스트릭.
  static int longestStreak(Iterable<DayRecord> records) {
    final sorted = records.toList()..sort((a, b) => a.date.compareTo(b.date));
    var best = 0;
    var run = 0;
    for (final r in sorted) {
      run = r.status == OccurrenceStatus.completed ? run + 1 : 0;
      if (run > best) best = run;
    }
    return best;
  }

  /// 출석 스트릭: 반복 할일을 하루 1개 이상 완료한 날이 이어진 일수.
  /// [records]는 모든 반복 할일의 기록. 기록이 없는 날은 끊지도 늘리지도 않는다.
  /// [frozenDates]는 프리즈를 쓴 날로, 완료한 날처럼 이어진 것으로 본다.
  static int attendanceStreak(
    Iterable<DayRecord> records, {
    required String today,
    Set<String> frozenDates = const {},
  }) {
    final completedByDate = <String, bool>{
      for (final d in frozenDates) d: true,
    };
    for (final r in records) {
      completedByDate[r.date] =
          (completedByDate[r.date] ?? false) ||
          r.status == OccurrenceStatus.completed;
    }
    final dates = completedByDate.keys.toList()..sort((a, b) => b.compareTo(a));
    var streak = 0;
    for (final date in dates) {
      if (daysBetween(date, today) < 0) continue;
      final done = completedByDate[date]!;
      if (date == today && !done) continue;
      if (!done) break;
      streak++;
    }
    return streak;
  }

  /// 달성률(%) = 완료 / (완료 + 결석). 둘 다 없으면 null.
  static int? achievementRate(Iterable<DayRecord> records) {
    var completed = 0;
    var absent = 0;
    for (final r in records) {
      if (r.status == OccurrenceStatus.completed) completed++;
      if (r.status == OccurrenceStatus.absent) absent++;
    }
    final total = completed + absent;
    return total == 0 ? null : completed * 100 ~/ total;
  }

  /// [date] 한 칸의 상태. 지난 날은 기록만, 오늘·앞으로는 반복 요일로 판단한다.
  static HabitDayStatus dayStatus({
    required String date,
    required String today,
    required OccurrenceStatus? record,
    required int repeatWeekdays,
    required String startDate,
    bool frozen = false,
  }) {
    if (record == OccurrenceStatus.completed) return HabitDayStatus.completed;
    final diff = daysBetween(today, date);
    if (diff < 0) {
      if (record != OccurrenceStatus.absent) return HabitDayStatus.none;
      return frozen ? HabitDayStatus.frozen : HabitDayStatus.absent;
    }
    final due = TodoRules.isRepeatDueOn(
      repeatWeekdays: repeatWeekdays,
      startDate: startDate,
      date: date,
    );
    if (!due) return HabitDayStatus.none;
    return diff == 0 ? HabitDayStatus.pending : HabitDayStatus.scheduled;
  }

  /// 오늘 아직 완료하지 않은 기록과 미래 기록을 빼고 최근 날짜부터 정렬한다.
  static List<DayRecord> _recentFirst(
    Iterable<DayRecord> records,
    String today,
  ) =>
      records
          .where(
            (r) =>
                daysBetween(r.date, today) > 0 ||
                (r.date == today && r.status == OccurrenceStatus.completed),
          )
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
}
