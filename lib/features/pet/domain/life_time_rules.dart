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

/// 생활 리듬 맞추기 (PRD 3.26). 함께하는 펫이 사용자가 할 일을 많이 끝내는 시간대로 바뀐다.
/// 수치는 초기값.
abstract final class RhythmRules {
  /// 살펴보는 기간(일).
  static const lookbackDays = 14;

  /// 바꾸려면 그 시간대에 이만큼 이상 끝내야 한다.
  static const minCount = 5;

  /// '아침형'처럼 화면에 쓰는 이름.
  static String typeLabel(LifeTime t) => '${t.label}형';

  /// 지난 기간 완료 시각(시)들로 새 시간대를 고른다. 가장 많이 끝낸 시간대가
  /// [minCount]개 이상이고 지금 시간대보다 많을 때만 그 시간대, 아니면 null.
  /// 가장 많은 시간대가 여럿이면 바꾸지 않는다.
  static LifeTime? adapt({
    required Iterable<int> completedHours,
    required LifeTime current,
  }) {
    final counts = <LifeTime, int>{};
    for (final h in completedHours) {
      final t = LifeTimeRules.at(h);
      counts[t] = (counts[t] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    final top = counts.values.reduce((a, b) => a > b ? a : b);
    final leaders = [
      for (final e in counts.entries)
        if (e.value == top) e.key,
    ];
    if (leaders.length != 1) return null;
    final best = leaders.single;
    if (best == current || top < minCount) return null;
    if (top <= (counts[current] ?? 0)) return null;
    return best;
  }

  /// 일주일에 한 번까지만 바뀐다. [changedOn]('yyyy-MM-dd')이 [today]와 같은 주(월~일)면 false.
  static bool canChange({required String? changedOn, required DateTime today}) {
    if (changedOn == null) return true;
    final changed = DateTime.parse(changedOn);
    DateTime monday(DateTime d) =>
        DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
    return monday(changed) != monday(today);
  }
}
