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

  // Phase 6 (PRD 3.32)
  /// 소품 위에 올라가 앉기 (음표)
  climb,

  /// 소품 속에서 머리만 빼꼼 (?)
  hide,

  /// 소품을 올려다보기 (?)
  lookUp,

  /// 화로·난로 옆에서 따뜻하게 졸기 (Zzz, 김)
  warm,

  /// 튜브에서 물장구 (물방울, 음표)
  splash,
}

/// 펫이 놀 때 소품이 하는 움직임 (PRD 3.32).
enum PropMotion {
  /// 옆으로 조금 굴러갔다 돌아온다
  roll,

  /// 좌우로 흔들린다
  wobble,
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
    'prop_tent': PropAction.hide,
    'prop_aquarium': PropAction.lookUp,
    'prop_musicbox': PropAction.push,
    // 테마 소품 (Phase 4, PRD 3.8)
    'prop_coffee_sack': PropAction.sniff,
    'prop_cafe_table': PropAction.cozy,
    'prop_rattan_bed': PropAction.rest,
    'prop_campfire': PropAction.warm,
    'prop_log_stool': PropAction.climb,
    'prop_pinecones': PropAction.sniff,
    'prop_yarn_basket': PropAction.push,
    'prop_blanket': PropAction.hide,
    'prop_stove': PropAction.warm,
    'prop_tea_table': PropAction.cozy,
    'prop_jar': PropAction.sniff,
    'prop_jegi': PropAction.push,
    // 테마 2차 (PRD 3.8)
    'prop_watermelon': PropAction.sniff,
    'prop_swim_ring': PropAction.splash,
    'prop_fan': PropAction.cozy,
    'prop_slide': PropAction.climb,
    'prop_ball_pit': PropAction.rest,
    'prop_blocks': PropAction.sniff,
    'prop_beanbag': PropAction.climb,
    'prop_books': PropAction.lookUp,
    'prop_record_player': PropAction.cozy,
    'prop_watering_can': PropAction.push,
    'prop_flower_basket': PropAction.sniff,
    'prop_garden_bench': PropAction.climb,
    // 계절·기념일 한정·교환소 소품 (Phase 5-5)
    'prop_tulips': PropAction.sniff,
    'prop_picnic_mat': PropAction.rest,
    'prop_bingsu': PropAction.sniff,
    'prop_beach_ball': PropAction.push,
    'prop_leaf_pile': PropAction.hide,
    'prop_pumpkins': PropAction.sniff,
    'prop_tangerines': PropAction.sniff,
    'prop_snow_cushion': PropAction.rest,
    'prop_bokjumeoni': PropAction.sniff,
    'prop_yut': PropAction.push,
    'prop_songpyeon': PropAction.sniff,
    'prop_moon_lantern': PropAction.cozy,
    'prop_xmas_tree': PropAction.lookUp,
    'prop_gift_box': PropAction.push,
    'prop_star_lamp': PropAction.cozy,
    'prop_paw_rug': PropAction.rest,
    'prop_pet_house': PropAction.hide,
    // 일반 테마 8개 채우기·테마 3차 (Phase 6-2, PRD 3.34)
    'prop_coffee_grinder': PropAction.push,
    'prop_latte_cup': PropAction.sniff,
    'prop_menu_board': PropAction.cozy,
    'prop_cafe_chair': PropAction.climb,
    'prop_pastry_case': PropAction.lookUp,
    'prop_camp_kettle': PropAction.sniff,
    'prop_cooler_box': PropAction.climb,
    'prop_sleeping_bag': PropAction.hide,
    'prop_camp_lantern': PropAction.lookUp,
    'prop_firewood': PropAction.sniff,
    'prop_snowman_plush': PropAction.push,
    'prop_knit_cushion': PropAction.rest,
    'prop_grandfather_clock': PropAction.lookUp,
    'prop_rocking_chair': PropAction.climb,
    'prop_paengi': PropAction.push,
    'prop_hanok_cushion': PropAction.rest,
    'prop_hanji_lamp': PropAction.cozy,
    'prop_brazier': PropAction.warm,
    'prop_folding_screen': PropAction.lookUp,
    'prop_sand_bucket': PropAction.push,
    'prop_bamboo_pillow': PropAction.rest,
    'prop_parasol': PropAction.cozy,
    'prop_hammock': PropAction.climb,
    'prop_kiddie_pool': PropAction.splash,
    'prop_crayon_box': PropAction.sniff,
    'prop_toy_car': PropAction.push,
    'prop_play_tent': PropAction.hide,
    'prop_trampoline': PropAction.push,
    'prop_rocking_horse': PropAction.climb,
    'prop_paper_ball': PropAction.push,
    'prop_typewriter': PropAction.sniff,
    'prop_reading_cushion': PropAction.rest,
    'prop_globe': PropAction.lookUp,
    'prop_library_ladder': PropAction.climb,
    'prop_seed_packets': PropAction.sniff,
    'prop_tall_cactus': PropAction.lookUp,
    'prop_hose_reel': PropAction.push,
    'prop_bird_bath': PropAction.splash,
    'prop_wheelbarrow': PropAction.hide,
    'prop_bread_basket': PropAction.sniff,
    'prop_rolling_pin': PropAction.push,
    'prop_paper_bag': PropAction.hide,
    'prop_cookie_jar': PropAction.sniff,
    'prop_bread_cushion': PropAction.rest,
    'prop_bakery_stool': PropAction.climb,
    'prop_cake_stand': PropAction.lookUp,
    'prop_oven': PropAction.warm,
    'prop_sheet_music': PropAction.sniff,
    'prop_tambourine': PropAction.push,
    'prop_metronome': PropAction.lookUp,
    'prop_drum': PropAction.push,
    'prop_guitar_case': PropAction.rest,
    'prop_piano_bench': PropAction.climb,
    'prop_speaker': PropAction.cozy,
    'prop_piano': PropAction.lookUp,
    'prop_clay_pots': PropAction.sniff,
    'prop_paint_cans': PropAction.sniff,
    'prop_wooden_top': PropAction.push,
    'prop_wood_crate': PropAction.hide,
    'prop_easel': PropAction.cozy,
    'prop_work_stool': PropAction.climb,
    'prop_pottery_wheel': PropAction.lookUp,
    'prop_kiln': PropAction.warm,
    'prop_rubber_duck': PropAction.push,
    'prop_soap_dish': PropAction.sniff,
    'prop_bath_salts': PropAction.sniff,
    'prop_bath_stool': PropAction.climb,
    'prop_bath_mat': PropAction.rest,
    'prop_towel_basket': PropAction.hide,
    'prop_washbasin': PropAction.splash,
    'prop_bathtub': PropAction.splash,
  };

  static PropAction? actionFor(String propId) => actions[propId];

  /// 펫이 놀 때 함께 움직이는 소품 (PRD 3.32). 없으면 가만히 있다.
  static const motions = {
    'prop_ball': PropMotion.roll,
    'prop_beach_ball': PropMotion.roll,
    'prop_jegi': PropMotion.roll,
    'prop_musicbox': PropMotion.wobble,
    'prop_record_player': PropMotion.wobble,
    'prop_yarn_basket': PropMotion.wobble,
    'prop_gift_box': PropMotion.wobble,
    'prop_swim_ring': PropMotion.wobble,
    // Phase 6-2
    'prop_coffee_grinder': PropMotion.wobble,
    'prop_snowman_plush': PropMotion.wobble,
    'prop_rocking_chair': PropMotion.wobble,
    'prop_paengi': PropMotion.wobble,
    'prop_sand_bucket': PropMotion.wobble,
    'prop_hammock': PropMotion.wobble,
    'prop_toy_car': PropMotion.roll,
    'prop_trampoline': PropMotion.wobble,
    'prop_rocking_horse': PropMotion.wobble,
    'prop_paper_ball': PropMotion.roll,
    'prop_globe': PropMotion.wobble,
    'prop_hose_reel': PropMotion.wobble,
    'prop_rolling_pin': PropMotion.roll,
    'prop_tambourine': PropMotion.wobble,
    'prop_metronome': PropMotion.wobble,
    'prop_drum': PropMotion.wobble,
    'prop_speaker': PropMotion.wobble,
    'prop_wooden_top': PropMotion.wobble,
    'prop_rubber_duck': PropMotion.wobble,
  };

  static PropMotion? motionFor(String propId) => motions[propId];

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
    PropAction.rest || PropAction.warm => 6000,
    PropAction.cozy || PropAction.climb => 4500,
    PropAction.hide => 5000,
    PropAction.lookUp => 3500,
    PropAction.sniff || PropAction.push || PropAction.splash => 3000,
  };

  /// 행동할 때 띄우는 감정 아이콘. 그 단계에 없는 아이콘('?'는 2단계부터)이면 음표.
  static Emote emoteFor(PropAction action, int stage) {
    final emote = switch (action) {
      PropAction.rest || PropAction.warm => Emote.sleep,
      PropAction.sniff ||
      PropAction.hide ||
      PropAction.lookUp => Emote.question,
      PropAction.push || PropAction.climb || PropAction.splash => Emote.note,
      PropAction.cozy => Emote.heart,
    };
    return PetExpressionRules.available(stage).contains(emote)
        ? emote
        : Emote.note;
  }
}

/// 전용 자리 (PRD 3.27): 위에 앉거나 속에 들어가 쉬는 소품(방석·라탄 침대·빈백·텐트 등)만
/// 펫 자리로 고를 수 있다. 고른 펫은 졸릴 때 그 소품으로 가서 잔다.
abstract final class PetBedRules {
  static bool canBeBed(String propId) =>
      switch (PropPlayRules.actions[propId]) {
        PropAction.rest || PropAction.climb || PropAction.hide => true,
        _ => false,
      };
}
