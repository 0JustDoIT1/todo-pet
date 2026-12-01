import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../domain/streak_rules.dart';
import '../domain/todo_enums.dart';

/// 습관 보기의 한 줄: 최근 7일 잔디와 현재 스트릭.
class HabitSummary {
  const HabitSummary({
    required this.todo,
    required this.streak,
    required this.recentDays,
  });

  final Todo todo;
  final int streak;

  /// 오늘 6일 전부터 오늘까지 7칸 (날짜, 상태).
  final List<({String date, HabitDayStatus status})> recentDays;
}

/// 습관 상세의 한 달.
class HabitMonth {
  const HabitMonth({
    required this.todo,
    required this.year,
    required this.month,
    required this.days,
    required this.rate,
    required this.currentStreak,
    required this.longestStreak,
  });

  final Todo todo;
  final int year;
  final int month;

  /// 1일부터 말일까지 (날짜, 상태).
  final List<({String date, HabitDayStatus status})> days;

  /// 이 달 달성률(%). 완료·결석 기록이 없으면 null.
  final int? rate;
  final int currentStreak;
  final int longestStreak;
}

/// 습관(반복 할일) 조회 (PRD F7·F8, 3.6). 스트릭은 저장하지 않고 회차 기록에서 계산한다.
class HabitService {
  HabitService(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  String get _today => dateKey(_now());

  /// 삭제하지 않은 반복 할일의 습관 요약.
  Future<List<HabitSummary>> habits() async {
    final today = _today;
    final frozen = await _frozenDates();
    final todos =
        await (_db.select(_db.todos)..where(
              (t) => t.deletedAt.isNull() & t.type.equalsValue(TodoType.repeat),
            ))
            .get();
    final result = <HabitSummary>[];
    for (final todo in todos) {
      final records = await _records(todo.id);
      final byDate = {for (final r in records) r.date: r.status};
      result.add(
        HabitSummary(
          todo: todo,
          streak: StreakRules.habitStreak(records, today: today),
          recentDays: [
            for (var i = -6; i <= 0; i++)
              _cell(todo, addDays(today, i), today, byDate, frozen),
          ],
        ),
      );
    }
    return result;
  }

  /// [todoId] 습관의 [year]년 [month]월 달력과 통계.
  Future<HabitMonth> month(int todoId, int year, int month) async {
    final today = _today;
    final todo =
        await (_db.select(_db.todos)..where(
              (t) => t.id.equals(todoId) & t.type.equalsValue(TodoType.repeat),
            ))
            .getSingleOrNull();
    if (todo == null) throw const TodoNotFound();

    final records = await _records(todoId);
    final byDate = {for (final r in records) r.date: r.status};
    final frozen = await _frozenDates();
    final first = dateKey(DateTime(year, month));
    final dayCount = DateTime(year, month + 1, 0).day;
    final prefix = first.substring(0, 8);

    return HabitMonth(
      todo: todo,
      year: year,
      month: month,
      days: [
        for (var d = 0; d < dayCount; d++)
          _cell(todo, addDays(first, d), today, byDate, frozen),
      ],
      rate: StreakRules.achievementRate(
        records.where((r) => r.date.startsWith(prefix)),
      ),
      currentStreak: StreakRules.habitStreak(records, today: today),
      longestStreak: StreakRules.longestStreak(records),
    );
  }

  /// 출석 스트릭. 삭제한 반복 할일의 지난 기록도 포함한다.
  Future<int> attendanceStreak() async {
    final rows = await (_db.select(_db.todoOccurrences).join([
      innerJoin(_db.todos, _db.todos.id.equalsExp(_db.todoOccurrences.todoId)),
    ])..where(_db.todos.type.equalsValue(TodoType.repeat))).get();
    return StreakRules.attendanceStreak(
      [
        for (final r in rows)
          (
            date: r.readTable(_db.todoOccurrences).date,
            status: r.readTable(_db.todoOccurrences).status,
          ),
      ],
      today: _today,
      frozenDates: await _frozenDates(),
    );
  }

  Future<Set<String>> _frozenDates() async => {
    for (final f in await _db.select(_db.streakFreezes).get()) f.date,
  };

  Future<List<DayRecord>> _records(int todoId) async {
    final rows = await (_db.select(
      _db.todoOccurrences,
    )..where((o) => o.todoId.equals(todoId))).get();
    return [for (final o in rows) (date: o.date, status: o.status)];
  }

  ({String date, HabitDayStatus status}) _cell(
    Todo todo,
    String date,
    String today,
    Map<String, OccurrenceStatus> byDate,
    Set<String> frozen,
  ) => (
    date: date,
    status: StreakRules.dayStatus(
      date: date,
      today: today,
      record: byDate[date],
      repeatWeekdays: todo.repeatWeekdays ?? 0,
      startDate: todo.startDate,
      frozen: frozen.contains(date),
    ),
  );
}

final habitServiceProvider = Provider<HabitService>(
  (ref) => HabitService(ref.watch(appDatabaseProvider), ref.watch(nowProvider)),
);
