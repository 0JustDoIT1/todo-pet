import '../../../core/error/app_exception.dart';
import 'foods.dart';
import 'taste_rules.dart';

/// 펫 표정 (PRD 3.5). 눈 감음은 화면에서 기본 표정과 교대로 쓴다.
/// sad: 기분이 낮을 때(배고프지 않을 때만).
enum PetExpression { neutral, happy, hungry, sad }

/// 시간 경과를 반영한 현재 수치. 저장값은 정수지만 계산은 실수로 한다.
class PetStats {
  const PetStats({required this.hunger, required this.mood});

  final double hunger;
  final double mood;

  int get hungerValue => PetRules.toDisplay(hunger);
  int get moodValue => PetRules.toDisplay(mood);
}

/// 펫 상태 규칙 (PRD 3.3, 기획서 3.2·3.4). 순수 함수만 둔다.
/// '초기값'이라고 적은 수치는 기획서에 없어 정한 값이며 조정할 수 있다.
abstract final class PetRules {
  static const initialStat = 80;
  static const maxStat = 100;

  /// 배고픔: 24시간에 100 → 0 (기획서 3.4).
  static const hungerPerHour = 100 / 24;

  /// 기분: 50시간에 100 → 0. 초기값.
  static const moodPerHour = 2.0;

  /// 탭: 마지막으로 오른 뒤 1시간이 지나야 다시 오르고, 하루 최대 10회 (PRD 3.3).
  /// 기분 +2·애정도 +1·쿨타임은 초기값.
  static const dailyTapLimit = 10;
  static const tapCooldown = Duration(hours: 1);
  static const tapMood = 2;
  static const tapAffection = 1;

  /// 애정도 50 이상이면 2단계, 150 이상이면 3단계 (기획서 3.2, PRD 3.7).
  static const stage2Affection = 50;
  static const stage3Affection = 150;
  static const maxStage = 3;

  /// 단짝 보상 (PRD 3.7, Phase 3): 애정도 300 '친한 친구', 500 '단짝'. 모습은 그대로.
  static const friendAffection = 300;
  static const bestieAffection = 500;

  /// 우정 레벨 (PRD 3.7, Phase 5): 단짝(500) 뒤 200마다 Lv 하나, Lv 10(2,500)이 끝. 초기값.
  static const friendshipStep = 200;
  static const maxFriendshipLevel = 10;

  /// 할 일 완료 1개마다 함께하는 펫 애정도 +2, 하루 최대 +10 (PRD 3.3, Phase 5). 초기값.
  static const todoAffection = 2;
  static const dailyTodoAffection = 10;

  /// 먹이로 오르는 애정도는 하루 합계 최대 +20 (PRD 3.3, Phase 5). 초기값.
  static const dailyFoodAffection = 20;

  static const nameMaxLength = 10;

  /// 시작 종 추가 입양 가격 (PRD 3.3 초기값).
  static const adoptionPrice = 400;

  /// 마지막 갱신 시각부터 지난 시간만큼 줄인 현재 수치.
  /// [moodRate]는 시간당 기분 감소(좋아하는 배경이면 줄어든다, PRD 3.12).
  static PetStats decayed({
    required int hunger,
    required int mood,
    required DateTime lastUpdatedAt,
    required DateTime now,
    double moodRate = moodPerHour,
  }) {
    final elapsed = now.difference(lastUpdatedAt);
    final hours = elapsed.isNegative
        ? 0.0
        : elapsed.inSeconds / Duration.secondsPerHour;
    return PetStats(
      hunger: _clamp(hunger - hours * hungerPerHour),
      mood: _clamp(mood - hours * moodRate),
    );
  }

  /// 저장·표시용 정수 (0~100).
  static int toDisplay(double value) => value.round().clamp(0, maxStat);

  /// 배고픔이 가득 차(100) 있으면 먹이를 살 수 없다 (PRD 3.3).
  static bool canFeed(PetStats stats) => stats.hungerValue < maxStat;

  /// 먹이를 먹은 뒤 수치. 좋아하는 먹이면 기분이 더 오른다 (PRD 3.12).
  static PetStats afterFood(
    PetStats stats,
    FoodItem food, {
    bool favorite = false,
  }) {
    final effect = TasteRules.foodEffect(food, favorite: favorite);
    return PetStats(
      hunger: _clamp(stats.hunger + effect.hunger),
      mood: _clamp(stats.mood + effect.mood),
    );
  }

  /// 탭으로 기분·애정도를 올릴 수 있는지. [tapDate]가 오늘이 아니면 횟수는 0부터.
  /// [lastGainAt]이 있으면 그 뒤 [tapCooldown]이 지나야 한다.
  static bool canGainFromTap({
    required int tapCount,
    required String? tapDate,
    required String today,
    DateTime? lastGainAt,
    DateTime? now,
  }) {
    if (lastGainAt != null &&
        now != null &&
        now.difference(lastGainAt) < tapCooldown) {
      return false;
    }
    return tapDate != today || tapCount < dailyTapLimit;
  }

  /// 오늘 탭 횟수 (날짜가 바뀌었으면 0).
  static int tapsToday({
    required int tapCount,
    required String? tapDate,
    required String today,
  }) => tapDate == today ? tapCount : 0;

  /// 애정도에 따른 단계. 단계는 내려가지 않는다.
  static int stageFor({required int stage, required int affection}) {
    final byAffection = affection >= stage3Affection
        ? 3
        : affection >= stage2Affection
        ? 2
        : 1;
    final next = byAffection > stage ? byAffection : stage;
    return next > maxStage ? maxStage : next;
  }

  /// 다음 단계가 되는 애정도. 마지막 단계면 null (홈 게이지, PRD 3.7).
  static int? nextStageAffection(int stage) => switch (stage) {
    1 => stage2Affection,
    2 => stage3Affection,
    _ => null,
  };

  /// 단짝 단계: 0 없음, 1 친한 친구, 2 단짝.
  static int bondLevel(int affection) => affection >= bestieAffection
      ? 2
      : affection >= friendAffection
      ? 1
      : 0;

  /// 우정 레벨 0~10 (PRD 3.7). 단짝(500)이 되기 전과 단짝 뒤 첫 200 동안은 0.
  /// 저장하지 않고 애정도에서 계산한다.
  static int friendshipLevel(int affection) {
    if (affection < bestieAffection) return 0;
    final level = (affection - bestieAffection) ~/ friendshipStep;
    return level > maxFriendshipLevel ? maxFriendshipLevel : level;
  }

  /// [level] 우정 레벨이 되는 애정도.
  static int friendshipAffection(int level) =>
      bestieAffection + level * friendshipStep;

  /// 애정도 게이지의 다음 목표 (PRD 3.7). 3단계 뒤에는 친한 친구·단짝,
  /// 그 뒤에는 다음 우정 레벨, Lv 10이면 null.
  static int? nextAffectionGoal({required int stage, required int affection}) {
    final byStage = nextStageAffection(stage);
    if (byStage != null) return byStage;
    switch (bondLevel(affection)) {
      case 0:
        return friendAffection;
      case 1:
        return bestieAffection;
    }
    final level = friendshipLevel(affection);
    if (level >= maxFriendshipLevel) return null;
    return friendshipAffection(level + 1);
  }

  /// 오늘 이미 오른 합계. [date]가 오늘이 아니면 0.
  static int usedToday({
    required String? date,
    required int sum,
    required String today,
  }) => date == today ? sum : 0;

  /// 하루 상한 안에서 실제로 오를 애정도. [usedToday]는 오늘 이미 오른 합계.
  static int cappedGain(
    int want, {
    required int usedToday,
    required int limit,
  }) {
    final left = limit - usedToday;
    if (left <= 0 || want <= 0) return 0;
    return want < left ? want : left;
  }

  /// 배고픔 이 값 이하면 배고픈 표정, 기분 이 값 이하면 우울한 표정. 초기값.
  static const hungryAt = 30;
  static const sadAt = 30;

  /// 기분 이 값 이상이면 기쁜 표정.
  static const happyAt = 70;

  /// 표정 선택: 배고픔 30 이하 → 배고픔, 기분 30 이하 → 우울, 기분 70 이상 → 기쁨, 그 외 기본.
  static PetExpression expression(PetStats stats) {
    if (stats.hungerValue <= hungryAt) return PetExpression.hungry;
    if (stats.moodValue <= sadAt) return PetExpression.sad;
    if (stats.moodValue >= happyAt) return PetExpression.happy;
    return PetExpression.neutral;
  }

  /// 이름 검증(앞뒤 공백 제거 후 1~10자). 정리한 이름을 돌려준다.
  static String validateName(String name) {
    final trimmed = name.trim();
    // 글자 수는 유니코드 코드포인트 기준 (한글 한 글자 = 1).
    if (trimmed.isEmpty || trimmed.runes.length > nameMaxLength) {
      throw const InvalidPetName();
    }
    return trimmed;
  }

  static double _clamp(double v) => v.clamp(0, maxStat.toDouble());
}
