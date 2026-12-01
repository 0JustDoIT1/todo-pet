import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../points/domain/point_reason.dart';
import '../../todo/domain/categories.dart';
import '../../todo/domain/streak_rules.dart';
import '../../todo/domain/todo_enums.dart';
import '../domain/stats_rules.dart';

/// 통계 한 화면(이번 주 또는 이번 달) (PRD 3.10).
class StatsSummary {
  const StatsSummary({
    required this.period,
    required this.range,
    required this.habitRate,
    required this.buckets,
    required this.bucketRates,
    required this.oneTimeDone,
    required this.checklistDone,
    required this.categories,
    required this.weekPoints,
    required this.weekHabitRate,
    required this.petComment,
  });

  final StatsPeriod period;
  final DateRange range;

  /// 기간 전체 습관 달성률(%). 기록이 없으면 null.
  final int? habitRate;
  final List<DateRange> buckets;
  final List<int?> bucketRates;
  final int oneTimeDone;
  final int checklistDone;
  final List<CategoryShare> categories;

  /// 이번 주 획득 포인트 = 완료 지급 − 취소 차감 (기간과 상관없이 이번 주).
  final int weekPoints;

  /// 이번 주 습관 달성률(%). 펫 한마디·표정의 기준 (기간과 상관없이 이번 주).
  final int? weekHabitRate;
  final String petComment;
}

/// 회차 기록을 읽어 통계를 만든다. 저장하지 않고 열 때마다 계산한다.
class StatsService {
  StatsService(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  Future<StatsSummary> summary(StatsPeriod period) async {
    final today = dateKey(_now());
    final range = StatsRules.range(period, today);
    final rows = await _occurrences(range);

    final habits = <DayRecord>[
      for (final r in rows)
        if (r.type == TodoType.repeat && StatsRules.isHabitRecord(r.status))
          (date: r.date, status: r.status),
    ];
    final done = rows.where((r) => r.status == OccurrenceStatus.completed);
    final buckets = StatsRules.buckets(period, today);

    final week = StatsRules.week(today);
    final weekHabits = period == StatsPeriod.week
        ? habits
        : <DayRecord>[
            for (final r in await _occurrences(week))
              if (r.type == TodoType.repeat &&
                  StatsRules.isHabitRecord(r.status))
                (date: r.date, status: r.status),
          ];

    final weekRate = StreakRules.achievementRate(weekHabits);
    return StatsSummary(
      period: period,
      range: range,
      habitRate: StreakRules.achievementRate(habits),
      buckets: buckets,
      bucketRates: StatsRules.bucketRates(buckets, habits),
      oneTimeDone: done.where((r) => r.type == TodoType.oneTime).length,
      checklistDone: done.where((r) => r.type == TodoType.checklist).length,
      categories: StatsRules.categoryShares(done.map((r) => r.categoryId), [
        for (final c in todoCategories) c.id,
      ]),
      weekPoints: await _earnedPoints(week),
      weekHabitRate: weekRate,
      petComment: StatsRules.petComment(weekRate),
    );
  }

  Future<
    List<
      ({
        String date,
        OccurrenceStatus status,
        TodoType type,
        String? categoryId,
      })
    >
  >
  _occurrences(DateRange range) async {
    final o = _db.todoOccurrences;
    final rows =
        await (_db.select(o).join([
              innerJoin(_db.todos, _db.todos.id.equalsExp(o.todoId)),
            ])..where(
              o.date.isBiggerOrEqualValue(range.start) &
                  o.date.isSmallerOrEqualValue(range.end),
            ))
            .get();
    return [
      for (final r in rows)
        (
          date: r.readTable(o).date,
          status: r.readTable(o).status,
          type: r.readTable(_db.todos).type,
          categoryId: r.readTable(_db.todos).categoryId,
        ),
    ];
  }

  Future<int> _earnedPoints(DateRange range) async {
    final p = _db.pointHistory;
    final rows =
        await (_db.select(p)..where(
              (h) =>
                  h.date.isBiggerOrEqualValue(range.start) &
                  h.date.isSmallerOrEqualValue(range.end) &
                  h.reason.isInValues([
                    PointReason.completion,
                    PointReason.cancel,
                  ]),
            ))
            .get();
    return rows.fold<int>(0, (sum, h) => sum + h.amount);
  }
}

final statsServiceProvider = Provider<StatsService>(
  (ref) => StatsService(ref.watch(appDatabaseProvider), ref.watch(nowProvider)),
);

/// 기간별 통계. 화면을 열 때마다 새로 계산한다.
final statsProvider = FutureProvider.autoDispose
    .family<StatsSummary, StatsPeriod>(
      (ref, period) => ref.watch(statsServiceProvider).summary(period),
    );
