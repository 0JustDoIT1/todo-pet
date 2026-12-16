import '../../../core/date/date_key.dart';

/// 주간 목표 규칙 (PRD 3.23). 한 주는 월~일.
abstract final class WeeklyGoalRules {
  static const minTarget = 5;
  static const maxTarget = 35;

  /// 기록이 없을 때 처음 목표.
  static const firstTarget = 7;

  /// 목표를 정할 때 보는 지난 주 수.
  static const lookbackWeeks = 4;

  /// 달성하면 받는 발자국.
  static const footprints = 2;

  /// [day]('yyyy-MM-dd')가 속한 주의 월요일.
  static String weekStart(String day) {
    final weekday = DateTime.parse(day).weekday; // 월 = 1
    return addDays(day, -(weekday - 1));
  }

  /// 그 주의 마지막 날(일요일).
  static String weekEnd(String weekStart) => addDays(weekStart, 6);

  /// 지난 주들 완료 수로 이번 주 목표를 정한다: 평균 × 1.1(반올림), 5~35.
  /// [pastWeeks]가 비면(처음 쓰는 주) [firstTarget].
  static int initialTarget(List<int> pastWeeks) {
    if (pastWeeks.isEmpty) return firstTarget;
    final recent = pastWeeks.take(lookbackWeeks);
    final avg = recent.reduce((a, b) => a + b) / recent.length;
    return clamp((avg * 1.1).round());
  }

  /// 목표를 5~35 안으로.
  static int clamp(int target) => target < minTarget
      ? minTarget
      : (target > maxTarget ? maxTarget : target);

  /// 이번 주에 목표를 직접 바꿀 수 있는지(한 번만).
  static bool canAdjust({required bool adjusted}) => !adjusted;

  /// [weekStarts](달성한 주의 월요일들)에서 [currentWeek]까지 이어진 연속 달성 주 수.
  /// 이번 주를 아직 달성하지 못했으면 지난 주부터 센다.
  static int achievedStreak(Set<String> weekStarts, String currentWeek) {
    var week = weekStarts.contains(currentWeek)
        ? currentWeek
        : addDays(currentWeek, -7);
    var streak = 0;
    while (weekStarts.contains(week)) {
      streak++;
      week = addDays(week, -7);
    }
    return streak;
  }
}
