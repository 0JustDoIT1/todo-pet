import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/stats/data/stats_service.dart';
import 'package:todo_pet/features/stats/domain/stats_rules.dart';
import 'package:todo_pet/features/todo/data/day_rollover_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late TodoService todos;
  late StatsService stats;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 30, 9); // 월요일
    final points = PointService(db, () => now);
    todos = TodoService(db, points, () => now);
    stats = StatsService(db, () => now);
  });
  tearDown(() => db.close());

  Future<void> nextDay() async {
    now = now.add(const Duration(days: 1));
    await DayRolloverService(db, () => now).run();
  }

  test('기록이 없으면 달성률 없음, 숫자는 0, 기록 없음 문구', () async {
    final s = await stats.summary(StatsPeriod.week);
    expect(s.habitRate, isNull);
    expect(s.bucketRates, everyElement(isNull));
    expect([s.oneTimeDone, s.checklistDone, s.weekPoints], [0, 0, 0]);
    expect(s.categories, isEmpty);
    expect(s.petComment, StatsRules.petComment(null));
  });

  test('습관 달성률·완료 수·카테고리·이번 주 포인트 (PRD 3.10)', () async {
    final habit = await todos.add(
      const TodoDraft(
        type: TodoType.repeat,
        title: '물 마시기',
        categoryId: 'health',
        repeatWeekdays: TodoRules.everyDay,
      ),
    );
    final once = await todos.add(
      const TodoDraft(
        type: TodoType.oneTime,
        title: '은행',
        categoryId: 'admin',
        difficulty: Difficulty.high,
        date: '2026-11-30',
      ),
    );
    final undo = await todos.add(
      const TodoDraft(
        type: TodoType.oneTime,
        title: '취소할 일',
        date: '2026-11-30',
      ),
    );

    // 월: 습관 완료, 한 번 할일 완료(+20), 다른 할일은 완료 후 취소
    await todos.complete(habit); // +10
    await todos.complete(once); // +20
    await todos.complete(undo); // +10
    await todos.cancel(undo); // -10
    // 화: 습관 안 함 → 수요일 넘김 때 결석
    await nextDay();
    await nextDay();
    // 수: 습관 완료
    await todos.complete(habit); // +10

    final s = await stats.summary(StatsPeriod.week);
    expect(s.habitRate, 66); // 완료 2 / (완료 2 + 결석 1)
    expect(s.bucketRates.sublist(0, 3), [100, 0, 100]);
    expect(s.oneTimeDone, 1); // 취소한 할일은 세지 않는다
    expect(s.checklistDone, 0);
    expect(s.categories, [
      (categoryId: 'health', count: 2, percent: 66),
      (categoryId: 'admin', count: 1, percent: 33),
    ]);
    expect(s.weekPoints, 40); // 10 + 20 + 10 − 10 + 10
    expect(s.weekHabitRate, 66);
    expect(s.petComment, StatsRules.petComment(66));

    // 이번 달 보기도 같은 기록을 센다(11월 30일은 11월, 12월 1·2일은 12월)
    final m = await stats.summary(StatsPeriod.month);
    expect(m.range, (start: '2026-12-01', end: '2026-12-31'));
    expect(m.habitRate, 50); // 12월: 결석 1(1일), 완료 1(2일)
    expect(m.weekPoints, 40); // 포인트는 기간과 상관없이 이번 주
    expect(m.petComment, s.petComment);
  });
}
