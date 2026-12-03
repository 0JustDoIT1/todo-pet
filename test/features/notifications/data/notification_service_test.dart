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

  test('처음 설정은 모두 켜짐, 08:00·21:00·20:00', () async {
    expect(await service.settings(), const NotificationSettings());
  });

  test('온보딩 전에는 예약을 모두 지우기만 한다', () async {
    scheduler.scheduled.add(
      PlannedNotification(
        id: 1,
        kind: NotificationKind.morning,
        at: DateTime(2026, 12, 3, 8),
        title: '',
        body: '',
      ),
    );
    await service.sync();
    expect(scheduler.cancelAllCount, 1);
    expect(scheduler.scheduled, isEmpty);
  });

  test('오늘 상태(펫 이름·남은 할일)로 7일치를 다시 짠다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await todos.add(
      const TodoDraft(type: TodoType.oneTime, title: '청소', date: '2026-12-03'),
    );
    await service.sync();
    // 습관 스트릭이 없어 아침·저녁만: 7일 × 2
    expect(scheduler.scheduled, hasLength(14));
    expect(scheduler.scheduled.first.title, '나비');
    final todayEvening = scheduler.scheduled.firstWhere(
      (n) => n.kind == NotificationKind.evening && n.at.day == 3,
    );
    expect(todayEvening.body, contains('1개'));

    // 오늘 할일을 끝내면 오늘 저녁 알림은 빠진다
    final item = (await todos.todayList()).single;
    await todos.complete(item.todo.id);
    await service.sync();
    expect(
      scheduler.scheduled.where(
        (n) => n.kind == NotificationKind.evening && n.at.day == 3,
      ),
      isEmpty,
    );
    expect(scheduler.scheduled, hasLength(13));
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
    await service.setEnabled(NotificationKind.morning, false);
    await service.setMinute(NotificationKind.evening, 22 * 60);
    expect(
      await service.settings(),
      const NotificationSettings(morning: false, eveningMinute: 22 * 60),
    );
    expect(scheduler.cancelAllCount, 2);
    // 아침 끔, 오늘 남은 할일 없음 → 내일부터 저녁 6건
    expect(scheduler.scheduled, hasLength(6));
    expect(scheduler.scheduled.every((n) => n.at.hour == 22), isTrue);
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
