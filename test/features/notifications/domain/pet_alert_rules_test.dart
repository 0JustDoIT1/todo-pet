import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/notifications/domain/notification_rules.dart';

/// 펫 알림 (Phase 4, F27, PRD 3.9).
void main() {
  TodayNotificationState state({double? hunger}) => TodayNotificationState(
    petName: '나비',
    remainingToday: 0,
    attendanceStreak: 0,
    habitDoneToday: false,
    petSheet: 'assets/pets/cat/stage2.png',
    petHunger: hunger,
  );

  group('배고파지는 시각', () {
    test('배고픔이 30이 되는 시각 (시간당 100/24)', () {
      // 50 → 30: 20 ÷ (100/24) = 4.8시간 = 288분
      expect(
        NotificationRules.hungryTime(
          hunger: 50,
          now: DateTime(2026, 12, 14, 9),
        ),
        DateTime(2026, 12, 14, 13, 48),
      );
    });

    test('밤 22시~8시에 걸리면 아침 8시로 미룬다', () {
      // 80 → 30: 12시간 → 22:00 → 다음날 08:00
      expect(
        NotificationRules.hungryTime(
          hunger: 80,
          now: DateTime(2026, 12, 14, 10),
        ),
        DateTime(2026, 12, 15, 8),
      );
      // 새벽 3시 → 그날 08:00
      expect(
        NotificationRules.outOfQuiet(DateTime(2026, 12, 15, 3, 10)),
        DateTime(2026, 12, 15, 8),
      );
      // 21:59는 그대로
      expect(
        NotificationRules.outOfQuiet(DateTime(2026, 12, 14, 21, 59)),
        DateTime(2026, 12, 14, 21, 59),
      );
    });

    test('이미 배고프면(30 이하) 넣지 않는다', () {
      expect(
        NotificationRules.hungryTime(
          hunger: 30,
          now: DateTime(2026, 12, 14, 9),
        ),
        isNull,
      );
    });
  });

  group('펫 알림 목록', () {
    final now = DateTime(2026, 12, 14, 9);

    test('배고파지는 시각 1건 + 3일 뒤 19시 보고 싶어요 1건, 펫 이름·펫 그림', () {
      final alerts = NotificationRules.petAlerts(
        state: state(hunger: 50),
        now: now,
      );
      expect(alerts.map((n) => n.at), [
        DateTime(2026, 12, 14, 13, 48),
        DateTime(2026, 12, 17, 19),
      ]);
      expect(alerts.every((n) => n.kind == NotificationKind.pet), isTrue);
      expect(alerts.every((n) => n.title == '나비'), isTrue);
      expect(
        alerts.every((n) => n.largeIconAsset == 'assets/pets/cat/stage2.png'),
        isTrue,
      );
      expect(alerts.first.body, contains('배'));
      expect(alerts.last.body, contains('보고 싶어'));
      // 다른 알림 id와 겹치지 않는다
      expect(alerts.map((n) => n.id).toSet(), hasLength(2));
      expect(
        alerts.map((n) => n.id),
        everyElement(
          isNot(anyOf(inInclusiveRange(100, 129), greaterThan(999))),
        ),
      );
    });

    test('이미 배고프면 보고 싶어요만', () {
      final alerts = NotificationRules.petAlerts(
        state: state(hunger: 20),
        now: now,
      );
      expect(alerts, hasLength(1));
      expect(alerts.single.at, DateTime(2026, 12, 17, 19));
    });

    test('펫이 없으면 없다', () {
      expect(
        NotificationRules.petAlerts(
          state: const TodayNotificationState(
            petName: null,
            remainingToday: 0,
            attendanceStreak: 0,
            habitDoneToday: false,
          ),
          now: now,
        ),
        isEmpty,
      );
    });

    test('하루 최대 1건: 같은 날이면 이른 것만', () {
      // 배고픔 100이라도 3일 뒤까지 가지 않으므로, 규칙만 확인한다:
      // 지금이 3일 뒤 19시와 같은 날이 되도록 배고픔이 아주 높은 경우는 없어서
      // 두 알림 날짜가 항상 다르다.
      final alerts = NotificationRules.petAlerts(
        state: state(hunger: 100),
        now: now,
      );
      final days = alerts.map((n) => DateTime(n.at.year, n.at.month, n.at.day));
      expect(days.toSet(), hasLength(alerts.length));
    });
  });

  test('펫 알림 설정은 전체 알림에 들어간다', () {
    expect(
      const NotificationSettings(todo: false, habit: false, timed: false).anyOn,
      isTrue,
    );
    expect(
      const NotificationSettings(
        todo: false,
        habit: false,
        timed: false,
        pet: false,
      ).anyOn,
      isFalse,
    );
  });
}
