/// 낮밤 시간대 (PRD 3.14). 시간대 경계는 초기값.
enum DayPhase {
  /// 새벽 05~07시: 연분홍
  dawn,

  /// 낮 07~17시: 그대로
  day,

  /// 저녁 17~19시: 주황
  evening,

  /// 밤 19~05시: 남색, 조금 어둡게
  night,
}

abstract final class DayPhaseRules {
  /// 현지 시각 [now]의 시간대. 시작 시각은 그 시간대에 넣는다(07:00은 낮).
  static DayPhase at(DateTime now) => switch (now.hour) {
    >= 5 && < 7 => DayPhase.dawn,
    >= 7 && < 17 => DayPhase.day,
    >= 17 && < 19 => DayPhase.evening,
    _ => DayPhase.night,
  };
}
