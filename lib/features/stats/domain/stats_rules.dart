import '../../../core/date/date_key.dart';
import '../../todo/domain/streak_rules.dart';
import '../../todo/domain/todo_enums.dart';

/// 통계 기간 (PRD 3.10).
enum StatsPeriod { week, month }

/// 날짜 범위 ('yyyy-MM-dd', 양끝 포함).
typedef DateRange = ({String start, String end});

/// 카테고리 한 줄. [categoryId]가 null이면 '카테고리 없음'.
typedef CategoryShare = ({String? categoryId, int count, int percent});

/// 통계 계산 규칙. 순수 함수만 둔다.
abstract final class StatsRules {
  /// [today]가 들어 있는 주(월~일).
  static DateRange week(String today) {
    final monday = addDays(today, -_weekdayIndex(today));
    return (start: monday, end: addDays(monday, 6));
  }

  /// [today]가 들어 있는 달(1일~말일).
  static DateRange month(String today) {
    final first = '${today.substring(0, 8)}01';
    final nextFirst = addDays(first, 32).substring(0, 8);
    return (start: first, end: addDays('${nextFirst}01', -1));
  }

  static DateRange range(StatsPeriod period, String today) =>
      period == StatsPeriod.week ? week(today) : month(today);

  /// 막대 묶음: 주는 하루씩 7개, 달은 주(월~일)마다 하나씩(달 밖 날짜는 뺌).
  static List<DateRange> buckets(StatsPeriod period, String today) {
    if (period == StatsPeriod.week) {
      final w = week(today);
      return [
        for (var i = 0; i < 7; i++)
          (start: addDays(w.start, i), end: addDays(w.start, i)),
      ];
    }
    final m = month(today);
    final out = <DateRange>[];
    var start = m.start;
    while (daysBetween(start, m.end) >= 0) {
      var end = addDays(start, 6 - _weekdayIndex(start));
      if (daysBetween(end, m.end) < 0) end = m.end;
      out.add((start: start, end: end));
      start = addDays(end, 1);
    }
    return out;
  }

  /// 묶음마다 습관 달성률(%). 완료·결석 기록이 없는 묶음은 null.
  static List<int?> bucketRates(
    List<DateRange> buckets,
    Iterable<DayRecord> records,
  ) => [
    for (final b in buckets)
      StreakRules.achievementRate(records.where((r) => _inRange(r.date, b))),
  ];

  /// 카테고리별 완료 수와 비중(%). 많은 순, 같으면 카테고리 목록 순서대로(없음은 맨 뒤).
  static List<CategoryShare> categoryShares(
    Iterable<String?> completedCategoryIds,
    List<String> categoryOrder,
  ) {
    final counts = <String?, int>{};
    for (final id in completedCategoryIds) {
      counts[id] = (counts[id] ?? 0) + 1;
    }
    final total = counts.values.fold(0, (a, b) => a + b);
    int order(String? id) {
      final i = id == null ? -1 : categoryOrder.indexOf(id);
      return i < 0 ? categoryOrder.length : i;
    }

    final keys = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : order(a).compareTo(order(b));
      });
    return [
      for (final k in keys)
        (categoryId: k, count: counts[k]!, percent: counts[k]! * 100 ~/ total),
    ];
  }

  /// 펫 한마디: 이번 주 습관 달성률 구간별 고정 문구 (PRD 3.10, 구간·문구는 초기값).
  static String petComment(int? weekRate) => switch (weekRate) {
    null => '습관을 하나 만들어 볼까요? 같이 해 봐요!',
    >= 80 => '최고예요! 이대로 쭉 가요!',
    >= 50 => '잘하고 있어요. 조금만 더 힘내요!',
    _ => '천천히 해도 괜찮아요. 오늘 하나만 해 봐요.',
  };

  /// 습관 기록만 (완료·결석). 취소는 뺀다.
  static bool isHabitRecord(OccurrenceStatus s) =>
      s == OccurrenceStatus.completed || s == OccurrenceStatus.absent;

  static bool _inRange(String date, DateRange r) =>
      daysBetween(r.start, date) >= 0 && daysBetween(date, r.end) >= 0;

  /// 월=0 … 일=6.
  static int _weekdayIndex(String key) {
    final bit = weekdayBit(key);
    var i = 0;
    while ((1 << i) != bit) {
      i++;
    }
    return i;
  }
}
