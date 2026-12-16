/// 시작 미션 (PRD 3.24). 이 순서로 하나씩 보여준다. [id]는 DB에 `mission:` + id로 남는다.
enum StartMission {
  createTodos('할 일 3개 만들기'),
  firstDone('할 일 하나 끝내기'),
  feed('펫에게 먹이 주기'),
  decorate('방 꾸미기 (배경이나 소품)'),
  habit('습관 만들기 (반복 할 일)'),
  attend3('출석 3일 이어 가기');

  const StartMission(this.label);
  final String label;

  String get key => 'mission:$name';
}

/// 미션 확인에 쓰는 기록.
class MissionStats {
  const MissionStats({
    required this.todosCreated,
    required this.totalCompleted,
    required this.fed,
    required this.decorated,
    required this.habitCreated,
    required this.attendanceStreak,
  });

  /// 만든 할 일 수(지운 것 포함).
  final int todosCreated;
  final int totalCompleted;
  final bool fed;

  /// 배경을 장착했거나 소품을 하나라도 놓았는지.
  final bool decorated;
  final bool habitCreated;
  final int attendanceStreak;
}

abstract final class MissionRules {
  /// 미션 하나에 발자국.
  static const footprints = 1;

  static bool done(StartMission m, MissionStats s) => switch (m) {
    StartMission.createTodos => s.todosCreated >= 3,
    StartMission.firstDone => s.totalCompleted >= 1,
    StartMission.feed => s.fed,
    StartMission.decorate => s.decorated,
    StartMission.habit => s.habitCreated,
    StartMission.attend3 => s.attendanceStreak >= 3,
  };

  /// 아직 달성 기록이 없고 이번에 조건을 채운 미션.
  static List<StartMission> newlyDone(MissionStats s, Set<String> doneKeys) => [
    for (final m in StartMission.values)
      if (!doneKeys.contains(m.key) && done(m, s)) m,
  ];

  /// 홈에 보여줄 다음 미션. 모두 했으면 null(칸을 숨김).
  static StartMission? next(Set<String> doneKeys) {
    for (final m in StartMission.values) {
      if (!doneKeys.contains(m.key)) return m;
    }
    return null;
  }
}
