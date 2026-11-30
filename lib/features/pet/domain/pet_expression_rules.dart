/// 감정 아이콘 (PRD 3.5). 시트 칸 순서와 같다:
/// 하트 | 음표 | 밥그릇 | Zzz | ! | ? | 반짝임 | 큰 하트.
enum Emote { heart, note, food, sleep, exclaim, question, sparkle, bigHeart }

/// 감정 아이콘을 띄우는 계기.
enum EmoteTrigger {
  /// 탭해서 기분·애정도가 올랐다
  tapGain,

  /// 탭했지만 오늘은 더 오르지 않는다
  tapNoGain,

  /// 먹이를 먹었다
  fed,

  /// 단계가 올랐다
  grewUp,

  /// 가만히 있다가 가끔
  idle,
}

/// 단계별 움직임 (PRD 3.5): 클수록 빠르고 멀리, 3단계는 가끔 점프·빙글.
class PetMotion {
  const PetMotion({
    required this.size,
    required this.speed,
    required this.maxStep,
    required this.pauseMinMs,
    required this.pauseMaxMs,
    required this.stepMs,
    required this.tricks,
  });

  /// 화면 크기(dp).
  final double size;

  /// 걷는 속도(방 너비 비율 / 초).
  final double speed;

  /// 한 번에 걷는 최대 거리(방 너비·높이 비율).
  final double maxStep;

  /// 멈춰 있는 시간 범위(ms).
  final int pauseMinMs;
  final int pauseMaxMs;

  /// 걷기 두 칸을 바꾸는 간격(ms).
  final int stepMs;

  /// 멈출 때 가끔 점프·빙글.
  final bool tricks;
}

/// 감정 아이콘·움직임 규칙. 순수 함수만 둔다.
abstract final class PetExpressionRules {
  /// 단계별로 쓸 수 있는 감정 아이콘. 단계가 오를수록 늘어난다.
  static Set<Emote> available(int stage) => {
    Emote.heart,
    Emote.note,
    Emote.food,
    Emote.sleep,
    if (stage >= 2) ...[Emote.exclaim, Emote.question],
    if (stage >= 3) ...[Emote.sparkle, Emote.bigHeart],
  };

  /// [trigger]에 띄울 감정 아이콘.
  /// [idle]일 때: 배고프면 밥그릇, 밤이면 Zzz, 아니면 [roll]로 단계별 후보 중 하나.
  static Emote emoteFor(
    EmoteTrigger trigger, {
    required int stage,
    bool hungry = false,
    bool night = false,
    int roll = 0,
  }) => switch (trigger) {
    EmoteTrigger.tapGain ||
    EmoteTrigger.fed => stage >= 3 ? Emote.bigHeart : Emote.heart,
    EmoteTrigger.tapNoGain => Emote.note,
    EmoteTrigger.grewUp =>
      stage >= 3
          ? Emote.sparkle
          : stage >= 2
          ? Emote.exclaim
          : Emote.heart,
    EmoteTrigger.idle =>
      hungry
          ? Emote.food
          : night
          ? Emote.sleep
          : _idlePool(stage)[roll.abs() % _idlePool(stage).length],
  };

  static List<Emote> _idlePool(int stage) => [
    Emote.note,
    if (stage >= 2) Emote.question,
    if (stage >= 3) Emote.sparkle,
  ];

  /// 밤(22시~7시)에는 Zzz를 띄운다.
  static bool isNight(int hour) => hour >= 22 || hour < 7;

  /// 단계별 움직임.
  static PetMotion motion(int stage) => switch (stage) {
    <= 1 => const PetMotion(
      size: 80,
      speed: 0.06,
      maxStep: 0.25,
      pauseMinMs: 2500,
      pauseMaxMs: 5000,
      stepMs: 320,
      tricks: false,
    ),
    2 => const PetMotion(
      size: 96,
      speed: 0.10,
      maxStep: 0.4,
      pauseMinMs: 1500,
      pauseMaxMs: 3500,
      stepMs: 240,
      tricks: false,
    ),
    _ => const PetMotion(
      size: 112,
      speed: 0.16,
      maxStep: 0.6,
      pauseMinMs: 1000,
      pauseMaxMs: 2500,
      stepMs: 180,
      tricks: true,
    ),
  };
}
