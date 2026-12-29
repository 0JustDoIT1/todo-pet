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

  /// 밤 그림(`<id>_night.png`, docs/ART_PROMPTS.md 22장)이 들어간 배경 (PRD 3.33).
  /// 그림을 넣을 때 여기에 id를 더한다. 없는 배경은 밤에도 낮 그림 + 남색 덮기.
  static const nightArt = {
    'bg_default',
    'bg_mint',
    'bg_garden',
    'bg_night',
    'bg_sakura',
    'bg_beach',
    'bg_cloud',
    'bg_cafe',
    'bg_camp',
    'bg_cabin',
    'bg_hanok',
    'bg_valley',
    'bg_playroom',
    'bg_study',
    'bg_greenhouse',
    'bg_bakery',
    'bg_music',
    'bg_workshop',
    'bg_bathroom',
  };

  /// [phase]에 [backgroundId]의 밤 그림을 쓰는지.
  static bool usesNightArt(DayPhase phase, String backgroundId) =>
      phase == DayPhase.night && nightArt.contains(backgroundId);
}
