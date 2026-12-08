import '../../../core/date/date_key.dart';
import '../../todo/domain/todo_enums.dart';
import '../../todo/domain/todo_rules.dart';

/// 알림 종류 (PRD 3.9). 남은 할 일·습관은 하루에 종류마다 최대 1건이라 하루 최대 2건이고,
/// 할 일 시각 알림은 따로 센다.
enum NotificationKind {
  /// 남은 할 일: 남은 할일이 있을 때 리마인드
  todo,

  /// 습관 위기: 출석 스트릭 3일 이상인데 오늘 완료한 반복 할일이 없을 때
  habit,

  /// 할 일 시각: 시각을 정한 할일마다 그 시각에 (시각은 할일마다 다르다)
  timed;

  /// 하루 한 번, 설정한 시각에 오는 알림.
  static const daily = [todo, habit];
}

/// 알림 설정. 시각은 자정부터 지난 분.
class NotificationSettings {
  const NotificationSettings({
    this.todo = true,
    this.todoMinute = 21 * 60,
    this.habit = true,
    this.habitMinute = 20 * 60,
    this.timed = true,
  });

  final bool todo;
  final int todoMinute;
  final bool habit;
  final int habitMinute;

  /// 할 일 시각 알림 켜짐. 시각은 할일마다 정한다.
  final bool timed;

  /// 전체 '알림 받기'. 하나라도 켜져 있으면 켜짐으로 보인다.
  bool get anyOn => todo || habit || timed;

  bool enabled(NotificationKind kind) => switch (kind) {
    NotificationKind.todo => todo,
    NotificationKind.habit => habit,
    NotificationKind.timed => timed,
  };

  /// 하루 한 번 알림([NotificationKind.daily])의 시각. 시각 알림은 할일마다 달라 쓰지 않는다.
  int minute(NotificationKind kind) => switch (kind) {
    NotificationKind.todo => todoMinute,
    NotificationKind.habit => habitMinute,
    NotificationKind.timed => throw ArgumentError.value(kind),
  };

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings &&
      other.todo == todo &&
      other.todoMinute == todoMinute &&
      other.habit == habit &&
      other.habitMinute == habitMinute &&
      other.timed == timed;

  @override
  int get hashCode => Object.hash(todo, todoMinute, habit, habitMinute, timed);
}

/// 시각을 정한 할일 (시각 알림 예약용).
class TimedTodo {
  const TimedTodo({
    required this.id,
    required this.title,
    required this.minute,
    required this.type,
    this.date,
    this.repeatWeekdays,
    required this.startDate,
    this.completed = false,
    this.completedToday = false,
  });

  final int id;
  final String title;

  /// 하루 중 몇 분째.
  final int minute;
  final TodoType type;

  /// 원타임·체크리스트의 지금 날짜 (지났으면 이월 중).
  final String? date;

  /// 반복 요일 비트마스크.
  final int? repeatWeekdays;
  final String startDate;

  /// 원타임·체크리스트를 완료했는지.
  final bool completed;

  /// 반복 할일의 오늘 회차를 완료했는지.
  final bool completedToday;
}

/// 알림 조건을 판단할 오늘 상태.
class TodayNotificationState {
  const TodayNotificationState({
    required this.petName,
    required this.remainingToday,
    required this.attendanceStreak,
    required this.habitDoneToday,
    this.petSheet,
    this.timedTodos = const [],
  });

  /// 활성 펫 이름. 없으면(온보딩 전) 알림을 하나도 예약하지 않는다.
  final String? petName;

  /// 오늘 할일 중 아직 완료하지 않은 수.
  final int remainingToday;

  /// 출석 스트릭(오늘은 완료했을 때만 센다).
  final int attendanceStreak;

  /// 오늘 완료한 반복 할일이 있는지.
  final bool habitDoneToday;

  /// 활성 펫 시트 그림 경로. 시각 알림의 큰 아이콘(첫 칸)으로 쓴다.
  final String? petSheet;

  /// 시각을 정한 할일 (삭제한 것은 빼고).
  final List<TimedTodo> timedTodos;
}

/// 예약할 알림 1건.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    this.body,
    this.largeIconAsset,
  });

  final int id;
  final NotificationKind kind;

  /// 울릴 현지 시각.
  final DateTime at;
  final String title;

  /// 본문. 시각 알림은 제목(할일 제목)만 있다.
  final String? body;

  /// 큰 아이콘으로 쓸 펫 시트 그림 경로 (첫 칸을 잘라 쓴다). 시각 알림만.
  final String? largeIconAsset;

  @override
  String toString() => 'PlannedNotification($id, $kind, $at)';
}

/// 알림 예약 규칙 (PRD 3.9).
abstract final class NotificationRules {
  /// 앞으로 며칠치를 예약하는지 (오늘 포함).
  static const days = 7;

  /// 습관 위기 알림을 보내는 출석 스트릭 기준.
  static const habitStreakThreshold = 3;

  /// 시각 알림을 한 번에 예약하는 최대 수 (가까운 것부터). 휴대폰 예약 수 한도를 넘지 않게.
  static const maxTimed = 60;

  /// 오늘부터 [days]일치 알림. 오늘 것은 지금 조건을 보고, 이미 지난 시각은 뺀다.
  /// 내일부터는 그날 상태를 알 수 없으니 앱을 다시 열거나 할일이 바뀔 때 새로 짠다.
  /// - 할 일: 오늘은 남은 할일이 있을 때만, 내일부터는 매일(문구는 묻는 말투)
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
      for (final kind in NotificationKind.daily) {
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
          NotificationKind.todo when !isToday =>
            '오늘 하루 어땠어? 남은 할 일이 있으면 같이 끝내자!',
          NotificationKind.todo when state.remainingToday > 0 =>
            '오늘 남은 할 일이 ${state.remainingToday}개 있어. 하나만 같이 끝내 볼까?',
          NotificationKind.todo => null,
          NotificationKind.habit when !streakAlive => null,
          NotificationKind.habit when !isToday =>
            '연속 기록이 이어지고 있어! 오늘도 습관 하나 같이 해 볼까?',
          NotificationKind.habit when !state.habitDoneToday =>
            '연속 ${state.attendanceStreak}일째 함께하고 있어! 오늘 습관도 하나 해 볼까?',
          NotificationKind.habit => null,
          NotificationKind.timed => null, // 시각 알림은 아래 _timed에서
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
    if (settings.timed) {
      result.addAll(_timed(state, now, petName));
    }
    return result;
  }

  /// 할 일 시각 알림 (PRD 3.1·3.9). 원타임·체크리스트는 그날부터 완료할 때까지 날마다
  /// (이월된 날도), 반복은 반복하는 날마다. 오늘 완료했거나 이미 지난 시각은 뺀다.
  /// 제목은 할일 제목, 본문 없이 펫 그림을 큰 아이콘으로.
  static List<PlannedNotification> _timed(
    TodayNotificationState state,
    DateTime now,
    String petName,
  ) {
    final today = dateKey(now);
    final result = <PlannedNotification>[];
    for (var day = 0; day < days; day++) {
      final key = addDays(today, day);
      for (final t in state.timedTodos) {
        final due = switch (t.type) {
          TodoType.repeat =>
            TodoRules.isRepeatDueOn(
                  repeatWeekdays: t.repeatWeekdays ?? 0,
                  startDate: t.startDate,
                  date: key,
                ) &&
                !(day == 0 && t.completedToday),
          TodoType.oneTime || TodoType.checklist =>
            !t.completed && t.date != null && daysBetween(t.date!, key) >= 0,
        };
        if (!due) continue;
        final at = DateTime(
          now.year,
          now.month,
          now.day + day,
          t.minute ~/ 60,
          t.minute % 60,
        );
        if (!at.isAfter(now)) continue;
        result.add(
          PlannedNotification(
            id: timedIdFor(t.id, day),
            kind: NotificationKind.timed,
            at: at,
            title: t.title,
            largeIconAsset: state.petSheet,
          ),
        );
      }
    }
    result.sort((a, b) => a.at.compareTo(b.at));
    return result.take(maxTimed).toList();
  }

  /// 종류·날짜(오늘부터 며칠 뒤)마다 다른 알림 id.
  static int idFor(NotificationKind kind, int day) =>
      100 + kind.index * 10 + day;

  /// 시각 알림 id: 할일·날짜마다 다르다 (하루 한 번 알림 id와 겹치지 않게 1000부터).
  static int timedIdFor(int todoId, int day) => 1000 + todoId * days + day;
}
