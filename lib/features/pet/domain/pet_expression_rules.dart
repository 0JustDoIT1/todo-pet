import 'pet_rules.dart';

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

  /// 좋아하는 먹이를 먹었다 (PRD 3.12)
  fedFavorite,

  /// 간식 등급을 먹었다 (PRD 3.31)
  fedSnack,

  /// 특별 등급을 먹었다 (PRD 3.31)
  fedSpecial,

  /// 단계가 올랐다
  grewUp,

  /// 가만히 있다가 가끔
  idle,

  /// 할 일 1개를 끝냈다 (PRD 3.22)
  completed,

  /// 할 일 2개 이상을 한꺼번에 끝냈거나 펫의 생활 시간대에 끝냈다 (PRD 3.22)
  completedBig,
}

/// 단계별 움직임 (PRD 3.5): 클수록 빠르고 멀리, 3단계는 가끔 점프·빙글.
class PetMotion {
  const PetMotion({
    this.roams = true,
    required this.size,
    required this.speed,
    required this.maxStep,
    required this.pauseMinMs,
    required this.pauseMaxMs,
    required this.stepMs,
    required this.tricks,
  });

  /// 돌아다니는지. 배고프면 멈춰서 기다린다.
  final bool roams;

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
    // 쓰다듬으면 수치가 오르든(쿨타임·하루 10회) 아니든 같은 하트. 오른 양은 게이지로 보인다.
    EmoteTrigger.tapGain ||
    EmoteTrigger.tapNoGain ||
    EmoteTrigger.fed ||
    EmoteTrigger.completed => stage >= 3 ? Emote.bigHeart : Emote.heart,
    // 반짝임은 3단계부터 (PRD 3.5). 그 전에는 하트.
    EmoteTrigger.completedBig => stage >= 3 ? Emote.sparkle : Emote.heart,
    // 좋아하는 먹이는 단계와 상관없이 큰 하트 (PRD 3.12)
    EmoteTrigger.fedFavorite || EmoteTrigger.fedSpecial => Emote.bigHeart,
    // 간식은 음표 (1단계부터 있음, PRD 3.31)
    EmoteTrigger.fedSnack => Emote.note,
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

  /// 밤(19시~05시, 졸림 행동·밤 배경과 같은 시간)에는 Zzz를 띄운다.
  static bool isNight(int hour) => hour >= 19 || hour < 5;

  /// 단계와 표정에 따른 움직임 (PRD 3.5).
  /// 배고프면 제자리에서 멈추고, 우울하면 느리게 조금만 걷는다. 크기는 단계대로.
  static PetMotion motionFor(int stage, PetExpression expression) {
    final m = motion(stage);
    return switch (expression) {
      PetExpression.hungry => PetMotion(
        roams: false,
        size: m.size,
        speed: m.speed,
        maxStep: m.maxStep,
        pauseMinMs: m.pauseMinMs,
        pauseMaxMs: m.pauseMaxMs,
        stepMs: m.stepMs,
        tricks: false,
      ),
      PetExpression.sad => PetMotion(
        size: m.size,
        speed: m.speed * 0.5,
        maxStep: m.maxStep * 0.4,
        pauseMinMs: m.pauseMinMs * 2,
        pauseMaxMs: m.pauseMaxMs * 2,
        stepMs: (m.stepMs * 1.5).round(),
        tricks: false,
      ),
      _ => m,
    };
  }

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
