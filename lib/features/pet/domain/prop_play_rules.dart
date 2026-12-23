import 'pet_expression_rules.dart';
import 'pet_rules.dart';

/// 소품에서 하는 행동 (PRD 3.15).
enum PropAction {
  /// 방석에 앉아 쉬기 (눈 감음, Zzz)
  rest,

  /// 화분 냄새 맡기 (?)
  sniff,

  /// 장난감 공 밀며 놀기 (콩콩 뛰기, 음표)
  push,

  /// 스탠드 조명 옆에서 쉬기 (하트)
  cozy,
}

/// 소품 상호작용 규칙 (PRD 3.15). 확률·시간은 초기값.
abstract final class PropPlayRules {
  /// 멈춰 있다가 다음에 움직일 때 소품에 갈 확률.
  static const chance = 0.3;

  /// 소품마다 정한 행동. 새 소품을 만들면 여기에 하나를 더한다. 없으면 가지 않는다.
  static const actions = {
    'prop_cushion': PropAction.rest,
    'prop_plant': PropAction.sniff,
    'prop_ball': PropAction.push,
    'prop_lamp': PropAction.cozy,
    'prop_tent': PropAction.rest,
    'prop_aquarium': PropAction.sniff,
    'prop_musicbox': PropAction.push,
    // 테마 소품 (Phase 4, PRD 3.8)
    'prop_coffee_sack': PropAction.sniff,
    'prop_cafe_table': PropAction.cozy,
    'prop_rattan_bed': PropAction.rest,
    'prop_campfire': PropAction.cozy,
    'prop_log_stool': PropAction.rest,
    'prop_pinecones': PropAction.sniff,
    'prop_yarn_basket': PropAction.push,
    'prop_blanket': PropAction.rest,
    'prop_stove': PropAction.cozy,
    'prop_tea_table': PropAction.cozy,
    'prop_jar': PropAction.sniff,
    'prop_jegi': PropAction.push,
    // 테마 2차 (PRD 3.8)
    'prop_watermelon': PropAction.sniff,
    'prop_swim_ring': PropAction.push,
    'prop_fan': PropAction.cozy,
    'prop_slide': PropAction.push,
    'prop_ball_pit': PropAction.rest,
    'prop_blocks': PropAction.sniff,
    'prop_beanbag': PropAction.rest,
    'prop_books': PropAction.sniff,
    'prop_record_player': PropAction.cozy,
    'prop_watering_can': PropAction.push,
    'prop_flower_basket': PropAction.sniff,
    'prop_garden_bench': PropAction.rest,
    // 계절·기념일 한정·교환소 소품 (Phase 5-5)
    'prop_tulips': PropAction.sniff,
    'prop_picnic_mat': PropAction.rest,
    'prop_bingsu': PropAction.sniff,
    'prop_beach_ball': PropAction.push,
    'prop_leaf_pile': PropAction.push,
    'prop_pumpkins': PropAction.sniff,
    'prop_tangerines': PropAction.sniff,
    'prop_snow_cushion': PropAction.rest,
    'prop_bokjumeoni': PropAction.sniff,
    'prop_yut': PropAction.push,
    'prop_songpyeon': PropAction.sniff,
    'prop_moon_lantern': PropAction.cozy,
    'prop_xmas_tree': PropAction.cozy,
    'prop_gift_box': PropAction.push,
    'prop_star_lamp': PropAction.cozy,
    'prop_paw_rug': PropAction.rest,
    'prop_pet_house': PropAction.rest,
  };

  static PropAction? actionFor(String propId) => actions[propId];

  /// 계열마다 좋아하는 놀이 (PRD 3.26). 수치 효과 없이 더 오래 하고 하트를 띄운다.
  static const favorites = <String, PropAction>{
    'cat': PropAction.rest,
    'dog': PropAction.push,
    'rabbit': PropAction.sniff,
    'hamster': PropAction.push,
    'penguin': PropAction.cozy,
    'fox': PropAction.push,
    'chick': PropAction.sniff,
    'bear': PropAction.rest,
    'hedgehog': PropAction.cozy,
  };

  /// 좋아하는 놀이는 이만큼 더 오래 한다.
  static const favoriteLength = 1.5;

  static bool isFavorite(String speciesId, PropAction action) =>
      favorites[speciesId] == action;

  /// [speciesId] 펫이 [action]을 하는 시간(ms). 좋아하는 놀이면 1.5배.
  static int durationFor(String speciesId, PropAction action) {
    final base = durationMs(action);
    return isFavorite(speciesId, action)
        ? (base * favoriteLength).round()
        : base;
  }

  /// 배고프거나 우울할 때는 하지 않는다.
  static bool canPlay(PetExpression expression) =>
      expression == PetExpression.neutral || expression == PetExpression.happy;

  /// 행동하는 시간(ms). 쉬기는 길게.
  static int durationMs(PropAction action) => switch (action) {
    PropAction.rest => 6000,
    PropAction.cozy => 4500,
    PropAction.sniff || PropAction.push => 3000,
  };

  /// 행동할 때 띄우는 감정 아이콘. 그 단계에 없는 아이콘('?'는 2단계부터)이면 음표.
  static Emote emoteFor(PropAction action, int stage) {
    final emote = switch (action) {
      PropAction.rest => Emote.sleep,
      PropAction.sniff => Emote.question,
      PropAction.push => Emote.note,
      PropAction.cozy => Emote.heart,
    };
    return PetExpressionRules.available(stage).contains(emote)
        ? emote
        : Emote.note;
  }
}

/// 전용 자리 (PRD 3.27): 위에 앉아 쉬는 소품(방석·라탄 침대·빈백 등)만 펫 자리로 고를 수 있다.
/// 고른 펫은 졸릴 때 그 소품 위로 가서 잔다.
abstract final class PetBedRules {
  static bool canBeBed(String propId) =>
      PropPlayRules.actions[propId] == PropAction.rest;
}
