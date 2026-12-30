import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/notifications/data/notification_scheduler.dart';
import 'package:todo_pet/features/notifications/data/notification_service.dart';
import 'package:todo_pet/features/notifications/domain/notification_rules.dart';
import 'package:todo_pet/features/onboarding/data/onboarding_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/todo/data/habit_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

/// 휴대폰 대신 예약·권한 요청을 기록한다.
class FakeScheduler implements NotificationScheduler {
  final scheduled = <PlannedNotification>[];
  final exactFlags = <bool>[];
  bool exactAllowed = false;
  int exactRequestCount = 0;
  int cancelAllCount = 0;
  int requestCount = 0;
  bool permitted = false;
  bool fail = false;

  @override
  Future<void> cancelAll() async {
    if (fail) throw Exception('플러그인 오류');
    cancelAllCount++;
    scheduled.clear();
  }

  @override
  Future<void> schedule(PlannedNotification n, {required bool exact}) async {
    scheduled.add(n);
    exactFlags.add(exact);
  }

  @override
  Future<bool> isPermitted() async => permitted;

  @override
  Future<bool> requestPermission() async {
    requestCount++;
    return permitted = true;
  }

  @override
  Future<bool> canScheduleExact() async => exactAllowed;

  @override
  Future<void> requestExactPermission() async {
    exactRequestCount++;
    exactAllowed = true;
  }

  @override
  Future<void> openSettings() async {}
}

void main() {
  late AppDatabase db;
  late FakeScheduler scheduler;
  late TodoService todos;
  late PetService pets;
  late NotificationService service;
  DateTime now() => DateTime(2026, 12, 3, 7);

  /// 펫 알림(Phase 4)은 따로 세므로 뺀 예약.
  List<PlannedNotification> daily() => [
    for (final n in scheduler.scheduled)
      if (n.kind != NotificationKind.pet) n,
  ];

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    scheduler = FakeScheduler();
    final points = PointService(db, now);
    todos = TodoService(db, points, now);
    pets = PetService(db, points, now, noTaste);
    service = NotificationService(
      db,
      scheduler,
      todos,
      HabitService(db, now),
      pets,
      now,
    );
  });
  tearDown(() => db.close());

  test('처음 설정은 모두 켜짐, 할 일 21:00·습관 20:00', () async {
    expect(await service.settings(), const NotificationSettings());
  });

  test('온보딩 전에는 예약을 모두 지우기만 한다', () async {
    scheduler.scheduled.add(
      PlannedNotification(
        id: 1,
        kind: NotificationKind.todo,
        at: DateTime(2026, 12, 3, 21),
        title: '',
        body: '',
      ),
    );
    await service.sync();
    expect(scheduler.cancelAllCount, 1);
    expect(scheduler.scheduled, isEmpty);
  });

  test('다시 짜기가 겹쳐 불려도 차례로 돌아 예약이 섞이거나 겹치지 않는다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await todos.add(
      const TodoDraft(type: TodoType.oneTime, title: '청소', date: '2026-12-03'),
    );
    // 할 일을 빠르게 두 번 바꾸면 sync()가 앞의 것이 끝나기 전에 또 불린다.
    await Future.wait([service.sync(), service.sync(), service.sync()]);
    final ids = [for (final n in scheduler.scheduled) n.id];
    expect(ids.toSet(), hasLength(ids.length));
    expect(daily(), hasLength(7));
  });

  test('오늘 상태(펫 이름·남은 할일)로 7일치를 다시 짠다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await todos.add(
      const TodoDraft(type: TodoType.oneTime, title: '청소', date: '2026-12-03'),
    );
    await service.sync();
    // 습관 스트릭이 없어 할 일 알림만: 7일 × 1
    expect(daily(), hasLength(7));
    expect(scheduler.scheduled.first.title, '나비');
    final todayTodo = scheduler.scheduled.firstWhere(
      (n) => n.kind == NotificationKind.todo && n.at.day == 3,
    );
    expect(todayTodo.body, contains('1개'));

    // 오늘 할일을 끝내면 오늘 할 일 알림은 빠진다
    final item = (await todos.todayList()).single;
    await todos.complete(item.todo.id);
    await service.sync();
    expect(
      scheduler.scheduled.where(
        (n) => n.kind == NotificationKind.todo && n.at.day == 3,
      ),
      isEmpty,
    );
    expect(daily(), hasLength(6));
  });

  test('반복 할일을 오늘 완료했는지 오늘 상태에 담는다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await todos.add(
      const TodoDraft(
        type: TodoType.repeat,
        title: '물',
        repeatWeekdays: TodoRules.everyDay,
      ),
    );
    expect((await service.todayState()).habitDoneToday, isFalse);
    await todos.complete((await todos.todayList()).single.todo.id);
    final s = await service.todayState();
    expect(s.habitDoneToday, isTrue);
    expect(s.remainingToday, 0);
    expect(s.attendanceStreak, 1);
  });

  test('설정을 바꾸면 저장하고 예약을 다시 짠다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await service.setEnabled(NotificationKind.habit, false);
    await service.setMinute(NotificationKind.todo, 22 * 60);
    expect(
      await service.settings(),
      const NotificationSettings(habit: false, todoMinute: 22 * 60),
    );
    expect(scheduler.cancelAllCount, 2);
    // 오늘 남은 할일 없음 → 내일부터 할 일 알림 6건
    expect(daily(), hasLength(6));
    expect(daily().every((n) => n.at.hour == 22), isTrue);
  });

  test('알림 받기를 끄면 모두 꺼지고 예약도 없다, 켜면 모두 켜진다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await service.setAll(false);
    expect(
      await service.settings(),
      const NotificationSettings(
        todo: false,
        habit: false,
        timed: false,
        pet: false,
      ),
    );
    expect(scheduler.scheduled, isEmpty);
    await service.setAll(true);
    expect((await service.settings()).anyOn, isTrue);
    expect(await service.settings(), const NotificationSettings());
  });

  test('시각을 정한 할일은 그 시각에 예약하고, 완료하면 오늘 것이 빠진다 (PRD 3.9)', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    final id = await todos.add(
      const TodoDraft(
        type: TodoType.oneTime,
        title: '보고서 쓰기',
        date: '2026-12-03',
        timeMinute: 15 * 60,
      ),
    );
    await service.sync();
    final timed = scheduler.scheduled
        .where((n) => n.kind == NotificationKind.timed)
        .toList();
    expect(timed.first.at, DateTime(2026, 12, 3, 15));
    expect(timed.first.title, '보고서 쓰기');
    expect(timed.first.largeIconAsset, startsWith('assets/pets/cat/'));
    // 못 하면 이월되니 다음 날들도 같은 시각
    expect(timed, hasLength(7));

    await todos.complete(id);
    await service.sync();
    expect(
      scheduler.scheduled.where((n) => n.kind == NotificationKind.timed),
      isEmpty,
    );
  });

  test('알람 및 리마인더를 허용하면 정확한 시각으로 다시 예약한다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await service.sync();
    expect(scheduler.exactFlags, isNotEmpty);
    expect(scheduler.exactFlags.every((e) => !e), isTrue);

    scheduler.exactFlags.clear();
    await service.requestExactPermission();
    expect(scheduler.exactRequestCount, 1);
    expect(scheduler.exactFlags, isNotEmpty);
    expect(scheduler.exactFlags.every((e) => e), isTrue);
  });

  test('권한은 한 번만 묻는다 (PRD 3.9)', () async {
    expect(await service.askOnce(), isTrue);
    expect(await service.askOnce(), isFalse);
    expect(scheduler.requestCount, 1);
    expect(
      (await db.select(db.userProfile).getSingle()).notificationAsked,
      isTrue,
    );
  });

  test('예약이 실패해도 오류를 밖으로 던지지 않는다', () async {
    scheduler.fail = true;
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await service.sync();
  });
}
