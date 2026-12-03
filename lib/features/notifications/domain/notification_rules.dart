/// 알림 종류 (PRD 3.9). 하루에 종류마다 최대 1건이라 하루 최대 3건이다.
enum NotificationKind {
  /// 아침: 오늘 할일 등록 유도
  morning,

  /// 저녁: 미완료 할일이 있을 때 리마인드
  evening,

  /// 습관 위기: 출석 스트릭 3일 이상인데 오늘 완료한 반복 할일이 없을 때
  habit,
}

/// 알림 설정. 시각은 자정부터 지난 분.
class NotificationSettings {
  const NotificationSettings({
    this.morning = true,
    this.morningMinute = 8 * 60,
    this.evening = true,
    this.eveningMinute = 21 * 60,
    this.habit = true,
    this.habitMinute = 20 * 60,
  });

  final bool morning;
  final int morningMinute;
  final bool evening;
  final int eveningMinute;
  final bool habit;
  final int habitMinute;

  bool enabled(NotificationKind kind) => switch (kind) {
    NotificationKind.morning => morning,
    NotificationKind.evening => evening,
    NotificationKind.habit => habit,
  };

  int minute(NotificationKind kind) => switch (kind) {
    NotificationKind.morning => morningMinute,
    NotificationKind.evening => eveningMinute,
    NotificationKind.habit => habitMinute,
  };

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings &&
      other.morning == morning &&
      other.morningMinute == morningMinute &&
      other.evening == evening &&
      other.eveningMinute == eveningMinute &&
      other.habit == habit &&
      other.habitMinute == habitMinute;

  @override
  int get hashCode => Object.hash(
    morning,
    morningMinute,
    evening,
    eveningMinute,
    habit,
    habitMinute,
  );
}

/// 알림 조건을 판단할 오늘 상태.
class TodayNotificationState {
  const TodayNotificationState({
    required this.petName,
    required this.remainingToday,
    required this.attendanceStreak,
    required this.habitDoneToday,
  });

  /// 활성 펫 이름. 없으면(온보딩 전) 알림을 하나도 예약하지 않는다.
  final String? petName;

  /// 오늘 할일 중 아직 완료하지 않은 수.
  final int remainingToday;

  /// 출석 스트릭(오늘은 완료했을 때만 센다).
  final int attendanceStreak;

  /// 오늘 완료한 반복 할일이 있는지.
  final bool habitDoneToday;
}

/// 예약할 알림 1건.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final NotificationKind kind;

  /// 울릴 현지 시각.
  final DateTime at;
  final String title;
  final String body;

  @override
  String toString() => 'PlannedNotification($id, $kind, $at)';
}

/// 알림 예약 규칙 (PRD 3.9).
abstract final class NotificationRules {
  /// 앞으로 며칠치를 예약하는지 (오늘 포함).
  static const days = 7;

  /// 습관 위기 알림을 보내는 출석 스트릭 기준.
  static const habitStreakThreshold = 3;

  /// 오늘부터 [days]일치 알림. 오늘 것은 지금 조건을 보고, 이미 지난 시각은 뺀다.
  /// 내일부터는 그날 상태를 알 수 없으니 앱을 다시 열거나 할일이 바뀔 때 새로 짠다.
  /// - 아침: 매일
  /// - 저녁: 오늘은 남은 할일이 있을 때만, 내일부터는 매일(문구는 묻는 말투)
  /// - 습관 위기: 출석 스트릭이 3일 이상일 때. 오늘은 습관을 아직 안 했을 때만
  static List<PlannedNotification> plan({
    required NotificationSettings settings,
    required TodayNotificationState state,
    required DateTime now,
  }) {
    final petName = state.petName;
    if (petName == null) return const [];
    final streakAlive = state.attendanceStreak >= habitStreakThreshold;

    final result = <PlannedNotification>[];
    for (var day = 0; day < days; day++) {
      final isToday = day == 0;
      for (final kind in NotificationKind.values) {
        if (!settings.enabled(kind)) continue;
        final minute = settings.minute(kind);
        final at = DateTime(
          now.year,
          now.month,
          now.day + day,
          minute ~/ 60,
          minute % 60,
        );
        if (isToday && !at.isAfter(now)) continue;

        final String? body = switch (kind) {
          NotificationKind.morning => '좋은 아침이야! 오늘 할 일을 같이 정해 볼까?',
          NotificationKind.evening when !isToday =>
            '오늘 하루 어땠어? 남은 할 일이 있으면 같이 끝내자!',
          NotificationKind.evening when state.remainingToday > 0 =>
            '오늘 남은 할 일이 ${state.remainingToday}개 있어. 하나만 같이 끝내 볼까?',
          NotificationKind.evening => null,
          NotificationKind.habit when !streakAlive => null,
          NotificationKind.habit when !isToday =>
            '연속 기록이 이어지고 있어! 오늘도 습관 하나 같이 해 볼까?',
          NotificationKind.habit when !state.habitDoneToday =>
            '연속 ${state.attendanceStreak}일째 함께하고 있어! 오늘 습관도 하나 해 볼까?',
          NotificationKind.habit => null,
        };
        if (body == null) continue;
        result.add(
          PlannedNotification(
            id: idFor(kind, day),
            kind: kind,
            at: at,
            title: petName,
            body: body,
          ),
        );
      }
    }
    return result;
  }

  /// 종류·날짜(오늘부터 며칠 뒤)마다 다른 알림 id.
  static int idFor(NotificationKind kind, int day) =>
      100 + kind.index * 10 + day;
}
