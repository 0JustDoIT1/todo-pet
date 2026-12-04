import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/notifications/domain/notification_rules.dart';

const state = TodayNotificationState(
  petName: '냥이',
  remainingToday: 2,
  attendanceStreak: 3,
  habitDoneToday: false,
);

List<PlannedNotification> plan({
  NotificationSettings settings = const NotificationSettings(),
  TodayNotificationState s = state,
  DateTime? now,
}) => NotificationRules.plan(
  settings: settings,
  state: s,
  now: now ?? DateTime(2026, 12, 3, 7),
);

Iterable<PlannedNotification> on(List<PlannedNotification> p, int day) =>
    p.where((n) => n.at.day == day);

void main() {
  test('펫이 없으면(온보딩 전) 아무것도 예약하지 않는다', () {
    expect(
      plan(
        s: const TodayNotificationState(
          petName: null,
          remainingToday: 1,
          attendanceStreak: 5,
          habitDoneToday: false,
        ),
      ),
      isEmpty,
    );
  });

  test('오늘부터 7일치, 하루 최대 2건, 기본 시각 할 일 21:00·습관 20:00 (PRD 3.9)', () {
    final p = plan();
    expect(p, hasLength(14));
    for (var day = 3; day <= 9; day++) {
      final times = {
        for (final n in on(p, day)) n.kind: (n.at.hour, n.at.minute),
      };
      expect(times, {
        NotificationKind.todo: (21, 0),
        NotificationKind.habit: (20, 0),
      });
    }
    expect(p.map((n) => n.id).toSet(), hasLength(14));
    expect(p.every((n) => n.title == '냥이'), isTrue);
  });

  test('오늘 이미 지난 시각은 빼고 내일부터는 그대로', () {
    final p = plan(now: DateTime(2026, 12, 3, 20, 30));
    expect(on(p, 3).map((n) => n.kind), [NotificationKind.todo]);
    expect(on(p, 4), hasLength(2));
    // 정각과 같으면 지난 것으로 본다
    final atEight = plan(now: DateTime(2026, 12, 3, 20));
    expect(on(atEight, 3).map((n) => n.kind), [NotificationKind.todo]);
  });

  test('할 일: 오늘 남은 할일이 없으면 오늘 것만 뺀다', () {
    final p = plan(
      s: const TodayNotificationState(
        petName: '냥이',
        remainingToday: 0,
        attendanceStreak: 0,
        habitDoneToday: false,
      ),
    );
    expect(on(p, 3), isEmpty);
    expect(on(p, 4).map((n) => n.kind), [NotificationKind.todo]);
    expect(
      on(plan(), 3).firstWhere((n) => n.kind == NotificationKind.todo).body,
      contains('2개'),
    );
  });

  test('습관 위기: 출석 스트릭 3일 미만이면 보내지 않는다', () {
    final p = plan(
      s: const TodayNotificationState(
        petName: '냥이',
        remainingToday: 1,
        attendanceStreak: 2,
        habitDoneToday: false,
      ),
    );
    expect(p.where((n) => n.kind == NotificationKind.habit), isEmpty);
  });

  test('습관 위기: 오늘 습관을 했으면 오늘 것만 뺀다', () {
    final p = plan(
      s: const TodayNotificationState(
        petName: '냥이',
        remainingToday: 1,
        attendanceStreak: 4,
        habitDoneToday: true,
      ),
    );
    expect(
      on(p, 3).map((n) => n.kind),
      isNot(contains(NotificationKind.habit)),
    );
    expect(on(p, 4).map((n) => n.kind), contains(NotificationKind.habit));
    expect(
      on(plan(), 3).firstWhere((n) => n.kind == NotificationKind.habit).body,
      contains('연속 3일째'),
    );
  });

  test('끈 종류는 빼고, 바꾼 시각을 쓴다', () {
    final p = plan(
      settings: const NotificationSettings(
        todo: true,
        todoMinute: 22 * 60 + 30,
        habit: false,
      ),
    );
    expect(p, hasLength(7));
    expect(p.every((n) => n.kind == NotificationKind.todo), isTrue);
    expect(p.every((n) => n.at.hour == 22 && n.at.minute == 30), isTrue);
  });

  test('달·해가 바뀌어도 날짜를 바르게 센다', () {
    final p = plan(now: DateTime(2026, 12, 30, 7));
    final days = p
        .map((n) => DateTime(n.at.year, n.at.month, n.at.day))
        .toSet();
    expect(days, hasLength(7));
    expect(days.last, DateTime(2027, 1, 5));
  });

  test('전체 알림: 하나라도 켜져 있으면 켜짐', () {
    expect(const NotificationSettings().anyOn, isTrue);
    expect(const NotificationSettings(todo: false).anyOn, isTrue);
    expect(
      const NotificationSettings(todo: false, habit: false).anyOn,
      isFalse,
    );
  });
}
