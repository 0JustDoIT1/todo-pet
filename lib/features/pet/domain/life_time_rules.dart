/// 생활 시간대 (PRD 3.26, Phase 5). 사람이 느끼는 그대로 하루를 여섯으로 나눈다.
/// 분위기만 바꾸고 애정도·포인트 같은 수치에는 쓰지 않는다. 이름이 DB에 저장되므로 바꾸지 않는다.
enum LifeTime {
  earlyMorning('이른 아침', 5, 7),
  morning('아침', 7, 10),
  day('낮', 10, 17),
  evening('저녁', 17, 20),
  night('밤', 20, 24),
  dawn('새벽', 0, 5);

  const LifeTime(this.label, this.startHour, this.endHour);

  final String label;

  /// 시작 시(포함)·끝 시(제외).
  final int startHour;
  final int endHour;

  static LifeTime? byId(String? id) {
    for (final t in values) {
      if (t.name == id) return t;
    }
    return null;
  }
}

abstract final class LifeTimeRules {
  /// [hour](0~23)가 속한 시간대.
  static LifeTime at(int hour) {
    for (final t in LifeTime.values) {
      if (hour >= t.startHour && hour < t.endHour) return t;
    }
    return LifeTime.dawn;
  }

  /// 계열 처음 시간대 (PRD 3.26). 모르는 계열은 낮.
  static LifeTime speciesDefault(String speciesId) => switch (speciesId) {
    'chick' => LifeTime.earlyMorning,
    'dog' || 'penguin' => LifeTime.morning,
    'bear' || 'rabbit' => LifeTime.day,
    'fox' => LifeTime.evening,
    'cat' || 'hamster' => LifeTime.night,
    'hedgehog' => LifeTime.dawn,
    _ => LifeTime.day,
  };

  /// 펫의 지금 생활 시간대. 저장값이 없거나 모르는 값이면 계열 처음 시간대.
  static LifeTime of({required String speciesId, String? stored}) =>
      LifeTime.byId(stored) ?? speciesDefault(speciesId);
}
