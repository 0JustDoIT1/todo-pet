import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/ui/pet_sprite.dart' show petSheetPath;
import '../../todo/data/habit_service.dart';
import '../../todo/data/todo_service.dart';
import '../../todo/domain/todo_enums.dart';
import '../domain/notification_rules.dart';
import 'notification_scheduler.dart';

/// 알림 설정 저장과 예약 맞추기 (PRD 3.9).
class NotificationService {
  NotificationService(
    this._db,
    this._scheduler,
    this._todos,
    this._habits,
    this._pets,
    this._now,
  );

  final AppDatabase _db;
  final NotificationScheduler _scheduler;
  final TodoService _todos;
  final HabitService _habits;
  final PetService _pets;
  final DateTime Function() _now;

  static NotificationSettings _fromRow(UserProfileData p) =>
      NotificationSettings(
        // 할 일 알림은 v6의 저녁 알림 칸을 쓴다. 아침 알림 칸은 쓰지 않는다 (2026-12-04).
        todo: p.notifyEvening,
        todoMinute: p.notifyEveningMinute,
        habit: p.notifyHabit,
        habitMinute: p.notifyHabitMinute,
        // 할 일 시각 알림은 쓰지 않던 v6 아침 알림 칸을 쓴다 (2026-12-08, 스키마 그대로).
        timed: p.notifyMorning,
        pet: p.notifyPet,
      );

  Stream<NotificationSettings> watchSettings() =>
      _db.select(_db.userProfile).watchSingle().map(_fromRow);

  Future<NotificationSettings> settings() async =>
      _fromRow(await _db.select(_db.userProfile).getSingle());

  Future<void> setEnabled(NotificationKind kind, bool on) async {
    await _db.update(_db.userProfile).write(switch (kind) {
      NotificationKind.todo => UserProfileCompanion(notifyEvening: Value(on)),
      NotificationKind.habit => UserProfileCompanion(notifyHabit: Value(on)),
      NotificationKind.timed => UserProfileCompanion(notifyMorning: Value(on)),
      NotificationKind.pet => UserProfileCompanion(notifyPet: Value(on)),
    });
    await sync();
  }

  /// 전체 '알림 받기': 할 일 시각·남은 할 일·습관·펫 알림을 함께 켜거나 끈다.
  Future<void> setAll(bool on) async {
    await _db
        .update(_db.userProfile)
        .write(
          UserProfileCompanion(
            notifyEvening: Value(on),
            notifyHabit: Value(on),
            notifyMorning: Value(on),
            notifyPet: Value(on),
          ),
        );
    await sync();
  }

  Future<void> setMinute(NotificationKind kind, int minute) async {
    await _db.update(_db.userProfile).write(switch (kind) {
      NotificationKind.todo => UserProfileCompanion(
        notifyEveningMinute: Value(minute),
      ),
      NotificationKind.habit => UserProfileCompanion(
        notifyHabitMinute: Value(minute),
      ),
      NotificationKind.timed ||
      NotificationKind.pet => throw ArgumentError.value(kind),
    });
    await sync();
  }

  /// 오늘 상태로 앞으로 7일치 예약을 다시 짠다. 앱을 열 때·날짜가 바뀔 때·할일이 바뀔 때·
  /// 설정을 바꿀 때 부른다. 모두 지우고 다시 넣으므로 오늘 조건이 사라진 알림도 빠진다.
  /// 권한이 없어도 예약은 해 둔다(나중에 허용하면 바로 울린다).
  /// '알람 및 리마인더'가 허용돼 있으면 정확한 시각에 예약한다.
  ///
  /// 여러 번 겹쳐 불려도 차례로 돈다: 지우기·예약이 섞이면 같은 알림이 겹쳐 쌓이고, 휴대폰
  /// 알림 패키지가 멈출 수 있다(빠르게 완료·취소할 때). 기다리는 다시 짜기가 이미 있으면
  /// 그것 하나로 합친다.
  Future<void> sync() {
    final waiting = _waitingSync;
    if (waiting != null) return waiting;
    final run = _syncChain.then((_) {
      _waitingSync = null;
      return _syncNow();
    });
    _waitingSync = run;
    _syncChain = run.catchError((Object _) {});
    return run;
  }

  Future<void> _syncChain = Future.value();
  Future<void>? _waitingSync;

  Future<void> _syncNow() async {
    final current = await settings();
    final state = await todayState();
    final now = _now();
    final plan = [
      ...NotificationRules.plan(settings: current, state: state, now: now),
      if (current.pet) ...NotificationRules.petAlerts(state: state, now: now),
    ];
    try {
      final exact = await _scheduler.canScheduleExact();
      await _scheduler.cancelAll();
      for (final n in plan) {
        await _scheduler.schedule(n, exact: exact);
      }
    } catch (e) {
      // 알림 예약이 실패해도 앱 사용은 막지 않는다.
      debugPrint('알림 예약 실패: ${e.runtimeType}');
    }
  }

  /// 알림 조건을 판단할 오늘 상태.
  Future<TodayNotificationState> todayState() async {
    final pet = await _pets.activePet();
    final today = await _todos.todayList();
    return TodayNotificationState(
      petName: pet?.pet.name,
      remainingToday: today
          .where((t) => t.status != OccurrenceStatus.completed)
          .length,
      attendanceStreak: await _habits.attendanceStreak(),
      habitDoneToday: today.any(
        (t) =>
            t.todo.type == TodoType.repeat &&
            t.status == OccurrenceStatus.completed,
      ),
      petSheet: pet == null
          ? null
          : petSheetPath(
              speciesId: pet.pet.speciesId,
              stage: pet.pet.stage,
              skinId: pet.pet.skinId,
            ),
      timedTodos: [
        for (final r in await _todos.timedTodos())
          TimedTodo(
            id: r.todo.id,
            title: r.todo.title,
            minute: r.todo.timeMinute!,
            type: r.todo.type,
            date: r.todo.date,
            repeatWeekdays: r.todo.repeatWeekdays,
            startDate: r.todo.startDate,
            completed: r.completed,
            completedToday: r.completedToday,
          ),
      ],
      petHunger: pet?.stats.hunger,
    );
  }

  /// 첫 완료 보상 안내 직후 한 번만 권한을 묻는다 (PRD 3.9). 이번에 물어서 허용받았으면 true,
  /// 이미 물었거나 거절했으면 false.
  Future<bool> askOnce() async {
    final profile = await _db.select(_db.userProfile).getSingle();
    if (profile.notificationAsked) return false;
    await _db
        .update(_db.userProfile)
        .write(const UserProfileCompanion(notificationAsked: Value(true)));
    return requestPermission();
  }

  Future<bool> isPermitted() async {
    try {
      return await _scheduler.isPermitted();
    } catch (e) {
      debugPrint('알림 권한 확인 실패: ${e.runtimeType}');
      return false;
    }
  }

  /// 설정에서 권한을 다시 묻는다. 휴대폰이 더 묻지 않으면 false.
  Future<bool> requestPermission() async {
    try {
      return await _scheduler.requestPermission();
    } catch (e) {
      debugPrint('알림 권한 요청 실패: ${e.runtimeType}');
      return false;
    }
  }

  Future<bool> canScheduleExact() async {
    try {
      return await _scheduler.canScheduleExact();
    } catch (e) {
      debugPrint('정확한 알람 확인 실패: ${e.runtimeType}');
      return false;
    }
  }

  /// '알람 및 리마인더' 화면을 열고, 돌아오면 예약을 다시 짠다(허용했으면 정확한 시각으로).
  Future<void> requestExactPermission() async {
    try {
      await _scheduler.requestExactPermission();
    } catch (e) {
      debugPrint('정확한 알람 권한 요청 실패: ${e.runtimeType}');
    }
    await sync();
  }

  /// 휴대폰 설정의 이 앱 알림 화면을 연다.
  Future<void> openSettings() async {
    try {
      await _scheduler.openSettings();
    } catch (e) {
      debugPrint('알림 설정 열기 실패: ${e.runtimeType}');
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(
    ref.watch(appDatabaseProvider),
    ref.watch(notificationSchedulerProvider),
    ref.watch(todoServiceProvider),
    ref.watch(habitServiceProvider),
    ref.watch(petServiceProvider),
    ref.watch(nowProvider),
  ),
);

final notificationSettingsProvider = StreamProvider<NotificationSettings>(
  (ref) => ref.watch(notificationServiceProvider).watchSettings(),
);
