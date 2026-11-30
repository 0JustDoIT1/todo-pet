import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/todo/data/day_rollover_service.dart';
import 'package:todo_pet/features/todo/data/habit_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/streak_rules.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late PointService points;
  late TodoService todos;
  late HabitService habits;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 25, 9); // 수요일
    points = PointService(db, () => now);
    todos = TodoService(db, points, () => now);
    habits = HabitService(db, () => now);
  });
  tearDown(() => db.close());

  Future<int> addDaily() => todos.add(
    const TodoDraft(
      type: TodoType.repeat,
      title: '물 마시기',
      repeatWeekdays: TodoRules.everyDay,
    ),
  );

  /// 하루 지나게 하고 날짜 넘김을 처리한다.
  Future<void> nextDay() async {
    now = now.add(const Duration(days: 1));
    await DayRolloverService(db, () => now).run();
  }

  test('반복 할일을 연속 완료하면 3번째부터 보너스를 받는다', () async {
    final id = await addDaily();
    expect(await todos.complete(id), 10); // 스트릭 1
    await nextDay();
    expect(await todos.complete(id), 10); // 스트릭 2
    await nextDay();
    expect(await todos.complete(id), 11); // 스트릭 3: +10%
  });

  test('결석하면 스트릭과 보너스가 처음부터', () async {
    final id = await addDaily();
    await todos.complete(id);
    await nextDay();
    await todos.complete(id);
    await nextDay(); // 이날은 안 함 → 다음 날 넘김 때 결석
    await nextDay();
    expect(await todos.complete(id), 10);
    expect((await habits.habits()).single.streak, 1);
  });

  test('습관 요약: 최근 7일 잔디와 스트릭, 출석 스트릭', () async {
    final id = await addDaily();
    await todos.complete(id);
    await nextDay();
    await todos.complete(id);
    await nextDay();

    final summary = (await habits.habits()).single;
    expect(summary.streak, 2);
    expect(summary.recentDays.length, 7);
    expect(summary.recentDays.last.status, HabitDayStatus.pending); // 오늘
    expect(summary.recentDays[5].status, HabitDayStatus.completed); // 어제
    expect(summary.recentDays.first.status, HabitDayStatus.none); // 시작 전
    expect(await habits.attendanceStreak(), 2);
  });

  test('월 달력: 그 달 달성률과 최장 스트릭', () async {
    final id = await addDaily();
    await todos.complete(id); // 25일 완료
    await nextDay(); // 26일 안 함
    await nextDay(); // 27일
    await todos.complete(id);

    final month = await habits.month(id, 2026, 11);
    expect(month.days.length, 30);
    expect(month.days[24].status, HabitDayStatus.completed);
    expect(month.days[25].status, HabitDayStatus.absent);
    expect(month.rate, 66);
    expect(month.currentStreak, 1);
    expect(month.longestStreak, 1);
  });
}
