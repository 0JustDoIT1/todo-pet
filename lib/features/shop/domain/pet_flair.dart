/// 펫 꾸밈 (PRD 3.27, 2026-12-23 액세서리 대신): 펫 그림에 얹지 않아 어떤 동작에서도 어색하지
/// 않은 것들. 톡톡 효과(누를 때·기쁜 순간 몸 둘레로 퍼짐)·주변 반짝임(몸 바깥에 떠돎)·생각 풍선
/// (감정 아이콘 풍선 모양). 전용 자리는 가진 소품을 고르는 것이라 여기 목록에 없다.
/// id는 DB(보유 아이템·포인트·발자국 이력·pets 칸)에 저장되므로 바꾸지 않는다. 가격은 초기값.
library;

import 'limited_rules.dart';
import 'shop_items.dart';

enum FlairSlot { trail, aura, bubble }

/// 생각 풍선 모양. 그림 없이 앱이 그린다.
enum BubbleStyle { round, cloud, heart, flower, star, square, drop, lace, moon }

/// 작은 입자 그림 (docs/ART_PROMPTS.md 19장). 그림이 없으면 앱이 비슷한 아이콘으로 대신 그린다.
/// [firefly]·[rainbowPaw]는 늘 코드로 그린다.
enum Particle {
  heart,
  petal,
  leaf,
  note,
  droplet,
  star,
  sparkle,
  bubble,
  butterfly,
  cherryBlossom,
  shell,
  mapleLeaf,
  snowflake,
  coin,
  moon,
  bell,
  // Phase 6-2 (docs/ART_PROMPTS.md 25장)
  clover,
  feather,
  candy,
  cloud,
  flour,
  sawdust,
  foam,
  firefly,
  rainbowPaw,
}

class PetFlair {
  const PetFlair({
    required this.id,
    required this.name,
    required this.slot,
    this.price,
    this.footprints,
    this.particle,
    this.bubbleStyle,
    this.season,
  }) : assert((price == null) != (footprints == null));

  final String id;
  final String name;
  final FlairSlot slot;

  /// 포인트로 살 때 가격 (상점 '펫' 탭). 교환소 것은 null.
  final int? price;

  /// 교환소에서 바꿀 때 발자국 수. 포인트로 사면 null.
  final int? footprints;

  /// 톡톡 효과·주변 반짝임에 쓰는 입자.
  final Particle? particle;

  /// 생각 풍선 모양.
  final BubbleStyle? bubbleStyle;

  /// 계절·기념일 테마 (PRD 3.28). 늘 팔고, 그 기간에는 앞에 나온다.
  final LimitedPeriod? season;
}

const petFlairs = [
  // 톡톡 효과 (포인트)
  PetFlair(
    id: 'trail_heart',
    name: '하트 톡톡',
    slot: FlairSlot.trail,
    price: 150,
    particle: Particle.heart,
  ),
  PetFlair(
    id: 'trail_petal',
    name: '꽃잎 톡톡',
    slot: FlairSlot.trail,
    price: 150,
    particle: Particle.petal,
  ),
  PetFlair(
    id: 'trail_leaf',
    name: '나뭇잎 톡톡',
    slot: FlairSlot.trail,
    price: 150,
    particle: Particle.leaf,
  ),
  PetFlair(
    id: 'trail_note',
    name: '음표 톡톡',
    slot: FlairSlot.trail,
    price: 200,
    particle: Particle.note,
  ),
  PetFlair(
    id: 'trail_droplet',
    name: '물방울 톡톡',
    slot: FlairSlot.trail,
    price: 200,
    particle: Particle.droplet,
  ),
  PetFlair(
    id: 'trail_star',
    name: '별 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.star,
  ),
  PetFlair(
    id: 'trail_rainbow',
    name: '무지개 발자국',
    slot: FlairSlot.trail,
    price: 300,
    particle: Particle.rainbowPaw,
  ),
  // 톡톡 효과 (Phase 6-2, PRD 3.34)
  PetFlair(
    id: 'trail_clover',
    name: '클로버 톡톡',
    slot: FlairSlot.trail,
    price: 150,
    particle: Particle.clover,
  ),
  PetFlair(
    id: 'trail_feather',
    name: '깃털 톡톡',
    slot: FlairSlot.trail,
    price: 200,
    particle: Particle.feather,
  ),
  PetFlair(
    id: 'trail_candy',
    name: '사탕 톡톡',
    slot: FlairSlot.trail,
    price: 200,
    particle: Particle.candy,
  ),
  PetFlair(
    id: 'trail_cloud',
    name: '구름 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.cloud,
  ),
  // 톡톡 효과 (계절·기념일 테마, PRD 3.28)
  PetFlair(
    id: 'trail_cherry',
    name: '벚꽃 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.cherryBlossom,
    season: LimitedPeriod.spring,
  ),
  PetFlair(
    id: 'trail_shell',
    name: '조개 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.shell,
    season: LimitedPeriod.summer,
  ),
  PetFlair(
    id: 'trail_maple',
    name: '단풍 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.mapleLeaf,
    season: LimitedPeriod.autumn,
  ),
  PetFlair(
    id: 'trail_snow',
    name: '눈송이 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.snowflake,
    season: LimitedPeriod.winter,
  ),
  PetFlair(
    id: 'trail_coin',
    name: '엽전 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.coin,
    season: LimitedPeriod.seollal,
  ),
  PetFlair(
    id: 'trail_moon',
    name: '보름달 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.moon,
    season: LimitedPeriod.chuseok,
  ),
  PetFlair(
    id: 'trail_bell',
    name: '종 톡톡',
    slot: FlairSlot.trail,
    price: 250,
    particle: Particle.bell,
    season: LimitedPeriod.christmas,
  ),
  // 톡톡 효과 (교환소)
  PetFlair(
    id: 'trail_sparkle',
    name: '반짝이 톡톡',
    slot: FlairSlot.trail,
    footprints: 20,
    particle: Particle.sparkle,
  ),
  // 주변 반짝임 (포인트)
  PetFlair(
    id: 'aura_sparkle',
    name: '반짝반짝',
    slot: FlairSlot.aura,
    price: 200,
    particle: Particle.sparkle,
  ),
  PetFlair(
    id: 'aura_bubble',
    name: '비눗방울',
    slot: FlairSlot.aura,
    price: 250,
    particle: Particle.bubble,
  ),
  PetFlair(
    id: 'aura_petal',
    name: '꽃잎 바람',
    slot: FlairSlot.aura,
    price: 250,
    particle: Particle.petal,
  ),
  PetFlair(
    id: 'aura_butterfly',
    name: '나비',
    slot: FlairSlot.aura,
    price: 300,
    particle: Particle.butterfly,
  ),
  PetFlair(
    id: 'aura_heart',
    name: '하트 방울',
    slot: FlairSlot.aura,
    price: 300,
    particle: Particle.heart,
  ),
  // 주변 반짝임 (Phase 6, PRD 3.34: 지금 있는 입자 그림을 다시 씀)
  PetFlair(
    id: 'aura_note',
    name: '음표 바람',
    slot: FlairSlot.aura,
    price: 200,
    particle: Particle.note,
  ),
  PetFlair(
    id: 'aura_leaf',
    name: '나뭇잎 바람',
    slot: FlairSlot.aura,
    price: 200,
    particle: Particle.leaf,
  ),
  PetFlair(
    id: 'aura_snow',
    name: '눈송이 바람',
    slot: FlairSlot.aura,
    price: 250,
    particle: Particle.snowflake,
  ),
  // 주변 반짝임 (교환소)
  PetFlair(
    id: 'aura_firefly',
    name: '반딧불',
    slot: FlairSlot.aura,
    footprints: 25,
    particle: Particle.firefly,
  ),
  PetFlair(
    id: 'aura_star',
    name: '별빛',
    slot: FlairSlot.aura,
    footprints: 30,
    particle: Particle.star,
  ),
  // 생각 풍선 (교환소)
  PetFlair(
    id: 'bubble_cloud',
    name: '구름 풍선',
    slot: FlairSlot.bubble,
    footprints: 10,
    bubbleStyle: BubbleStyle.cloud,
  ),
  PetFlair(
    id: 'bubble_square',
    name: '네모 말풍선',
    slot: FlairSlot.bubble,
    footprints: 10,
    bubbleStyle: BubbleStyle.square,
  ),
  PetFlair(
    id: 'bubble_heart',
    name: '하트 풍선',
    slot: FlairSlot.bubble,
    footprints: 15,
    bubbleStyle: BubbleStyle.heart,
  ),
  PetFlair(
    id: 'bubble_flower',
    name: '꽃 풍선',
    slot: FlairSlot.bubble,
    footprints: 15,
    bubbleStyle: BubbleStyle.flower,
  ),
  PetFlair(
    id: 'bubble_star',
    name: '별 풍선',
    slot: FlairSlot.bubble,
    footprints: 20,
    bubbleStyle: BubbleStyle.star,
  ),
  // 생각 풍선 (Phase 6, PRD 3.34)
  PetFlair(
    id: 'bubble_drop',
    name: '물방울 풍선',
    slot: FlairSlot.bubble,
    footprints: 10,
    bubbleStyle: BubbleStyle.drop,
  ),
  PetFlair(
    id: 'bubble_lace',
    name: '레이스 풍선',
    slot: FlairSlot.bubble,
    footprints: 15,
    bubbleStyle: BubbleStyle.lace,
  ),
  PetFlair(
    id: 'bubble_moon',
    name: '달 풍선',
    slot: FlairSlot.bubble,
    footprints: 20,
    bubbleStyle: BubbleStyle.moon,
  ),
];

PetFlair? flairById(String? id) {
  for (final f in petFlairs) {
    if (f.id == id) return f;
  }
  return null;
}

/// 상점 '펫' 탭에서 포인트로 파는 [slot] 꾸밈. 계절 것은 [seasonsFirst] 순서(지금 기간 먼저)로
/// 일반 것 뒤에 둔다.
List<PetFlair> shopFlairs(FlairSlot slot, List<LimitedPeriod> seasonsFirst) => [
  for (final f in petFlairs)
    if (f.slot == slot && f.price != null && f.season == null) f,
  for (final p in seasonsFirst)
    for (final f in petFlairs)
      if (f.slot == slot && f.price != null && f.season == p) f,
];

/// 교환소의 꾸밈.
List<PetFlair> get exchangeFlairs => [
  for (final f in petFlairs)
    if (f.footprints != null) f,
];

/// 보유 아이템 종류.
ItemKind kindOf(FlairSlot slot) => switch (slot) {
  FlairSlot.trail => ItemKind.trail,
  FlairSlot.aura => ItemKind.aura,
  FlairSlot.bubble => ItemKind.bubble,
};

/// 2026-12-23에 뺀 액세서리 (예전 PRD 3.27). 산 것을 돌려줄 때만 쓴다: 포인트로 샀으면 [price],
/// 교환소에서 바꿨으면 [footprints] 만큼.
const retiredAccessories = <String, ({int? price, int? footprints})>{
  'acc_strawberry_cap': (price: 150, footprints: null),
  'acc_pink_ribbon': (price: 150, footprints: null),
  'acc_daisy_crown': (price: 200, footprints: null),
  'acc_knit_beanie': (price: 250, footprints: null),
  'acc_straw_hat': (price: 300, footprints: null),
  'acc_red_scarf': (price: 200, footprints: null),
  'acc_bow_tie': (price: 200, footprints: null),
  'acc_gold_crown': (price: 400, footprints: null),
  'acc_acorn_cap': (price: null, footprints: 10),
  'acc_heart_locket': (price: null, footprints: 15),
  'acc_petal_collar': (price: null, footprints: 20),
  'acc_star_hat': (price: null, footprints: 25),
  'acc_sakura_pin': (price: 250, footprints: null),
  'acc_flower_lei': (price: 250, footprints: null),
  'acc_beret': (price: 250, footprints: null),
  'acc_pompom_band': (price: 250, footprints: null),
  'acc_jobawi': (price: 250, footprints: null),
  'acc_otgoreum': (price: 250, footprints: null),
  'acc_santa_hat': (price: 250, footprints: null),
};
