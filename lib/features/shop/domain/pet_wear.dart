/// 펫 액세서리·내 펫 카드 테두리 (PRD 3.25·3.27, Phase 5-4). id는 DB(보유 아이템·
/// 포인트·발자국 이력·pets.accessory_id·card_frame_id)에 저장되므로 바꾸지 않는다.
/// 가격·발자국 수는 초기값.
library;

import 'limited_rules.dart';
import 'shop_items.dart';

/// 액세서리가 놓이는 자리. 얼굴 위(안경 등)는 계열·칸마다 얼굴이 달라 쓰지 않는다.
enum AccessorySlot { head, neck }

class PetAccessory {
  const PetAccessory({
    required this.id,
    required this.name,
    required this.slot,
    this.price,
    this.footprints,
    this.scale = 0.7,
    this.limited,
  }) : assert((price == null) != (footprints == null));

  /// 펫에 겹쳐 그릴 때 폭: 머리 폭(머리 자리)이나 목 폭(목 자리)에 곱하는 값.
  final double scale;

  /// 계절·기념일 한정 (PRD 3.28). 있으면 그 기간에만 상점 '한정' 묶음에 나온다.
  final LimitedPeriod? limited;

  final String id;
  final String name;
  final AccessorySlot slot;

  /// 포인트로 살 때 가격. 교환소 한정이면 null.
  final int? price;

  /// 교환소에서 바꿀 때 발자국 수. 포인트로 사면 null.
  final int? footprints;

  /// 그림 경로 `assets/accessories/<id>.png` (긴 변 32, docs/ART_PROMPTS.md 16·17장).
  String get asset => 'assets/accessories/$id.png';
}

const petAccessories = [
  // 포인트 (상점 '펫' 탭 '액세서리')
  PetAccessory(
    id: 'acc_strawberry_cap',
    name: '딸기 꼭지 모자',
    slot: AccessorySlot.head,
    price: 150,
    scale: 0.5,
  ),
  PetAccessory(
    id: 'acc_pink_ribbon',
    name: '분홍 리본',
    slot: AccessorySlot.head,
    price: 150,
    scale: 0.55,
  ),
  PetAccessory(
    id: 'acc_daisy_crown',
    name: '데이지 화관',
    slot: AccessorySlot.head,
    price: 200,
    scale: 0.75,
  ),
  PetAccessory(
    id: 'acc_knit_beanie',
    name: '방울 니트 비니',
    slot: AccessorySlot.head,
    price: 250,
    scale: 0.7,
  ),
  PetAccessory(
    id: 'acc_straw_hat',
    name: '밀짚모자',
    slot: AccessorySlot.head,
    price: 300,
    scale: 0.85,
  ),
  PetAccessory(
    id: 'acc_red_scarf',
    name: '빨간 목도리',
    slot: AccessorySlot.neck,
    price: 200,
    scale: 0.95,
  ),
  PetAccessory(
    id: 'acc_bow_tie',
    name: '나비넥타이',
    slot: AccessorySlot.neck,
    price: 200,
    scale: 0.5,
  ),
  PetAccessory(
    id: 'acc_gold_crown',
    name: '작은 금관',
    slot: AccessorySlot.head,
    price: 400,
    scale: 0.55,
  ),
  // 교환소 한정 (발자국)
  PetAccessory(
    id: 'acc_acorn_cap',
    name: '도토리 모자',
    slot: AccessorySlot.head,
    footprints: 10,
    scale: 0.6,
  ),
  PetAccessory(
    id: 'acc_heart_locket',
    name: '하트 목걸이',
    slot: AccessorySlot.neck,
    footprints: 15,
    scale: 0.6,
  ),
  PetAccessory(
    id: 'acc_petal_collar',
    name: '꽃잎 깃',
    slot: AccessorySlot.neck,
    footprints: 20,
    scale: 0.85,
  ),
  PetAccessory(
    id: 'acc_star_hat',
    name: '별 고깔 모자',
    slot: AccessorySlot.head,
    footprints: 25,
    scale: 0.6,
  ),
];

/// 그림이 들어와 화면에 보여 줄 수 있는 액세서리. 그림이 오기 전에는 상점·교환소·
/// 내 펫 화면에 보이지 않는다 (PRD 3.27). 그림을 넣으면 id를 더한다.
const accessoryArtReady = {
  'acc_strawberry_cap',
  'acc_pink_ribbon',
  'acc_daisy_crown',
  'acc_knit_beanie',
  'acc_straw_hat',
  'acc_red_scarf',
  'acc_bow_tie',
  'acc_gold_crown',
  'acc_acorn_cap',
  'acc_heart_locket',
  'acc_petal_collar',
  'acc_star_hat',
  'acc_sakura_pin',
  'acc_flower_lei',
  'acc_beret',
  'acc_pompom_band',
  'acc_jobawi',
  'acc_otgoreum',
  'acc_santa_hat',
};

/// 계절·기념일 한정 액세서리 (Phase 5-5, PRD 3.28, docs/ART_PROMPTS.md 17장). 포인트로 산다.
const limitedAccessories = [
  PetAccessory(
    id: 'acc_sakura_pin',
    name: '벚꽃 머리핀',
    slot: AccessorySlot.head,
    price: 250,
    scale: 0.55,
    limited: LimitedPeriod.spring,
  ),
  PetAccessory(
    id: 'acc_flower_lei',
    name: '하와이 꽃목걸이',
    slot: AccessorySlot.neck,
    price: 250,
    scale: 0.9,
    limited: LimitedPeriod.summer,
  ),
  PetAccessory(
    id: 'acc_beret',
    name: '단풍 베레모',
    slot: AccessorySlot.head,
    price: 250,
    scale: 0.7,
    limited: LimitedPeriod.autumn,
  ),
  PetAccessory(
    id: 'acc_pompom_band',
    name: '털방울 머리띠',
    slot: AccessorySlot.head,
    price: 250,
    scale: 0.8,
    limited: LimitedPeriod.winter,
  ),
  PetAccessory(
    id: 'acc_jobawi',
    name: '조바위',
    slot: AccessorySlot.head,
    price: 250,
    scale: 0.7,
    limited: LimitedPeriod.seollal,
  ),
  PetAccessory(
    id: 'acc_otgoreum',
    name: '색동 옷고름',
    slot: AccessorySlot.neck,
    price: 250,
    scale: 0.7,
    limited: LimitedPeriod.chuseok,
  ),
  PetAccessory(
    id: 'acc_santa_hat',
    name: '산타 모자',
    slot: AccessorySlot.head,
    price: 250,
    scale: 0.75,
    limited: LimitedPeriod.christmas,
  ),
];

/// 늘 파는 것 + 한정 액세서리 전부 (보유·입히기에서 찾을 때).
const allAccessories = [...petAccessories, ...limitedAccessories];

/// [now]에 상점 '한정' 묶음에 나오는 액세서리 (PRD 3.28).
List<PetAccessory> limitedAccessoriesOpen(DateTime now) => [
  for (final p in LimitedRules.open(now))
    for (final a in limitedAccessories)
      if (a.limited == p && accessoryArtReady.contains(a.id)) a,
];

/// 카드 테두리 무늬. 그림 파일 없이 앱이 그린다.
enum FrameStyle { ribbon, check, stars, vines, clouds, rainbow }

class CardFrame {
  const CardFrame({
    required this.id,
    required this.name,
    required this.style,
    required this.footprints,
  });

  final String id;
  final String name;
  final FrameStyle style;

  /// 교환소에서 바꿀 때 발자국 수.
  final int footprints;
}

const cardFrames = [
  CardFrame(
    id: 'frame_ribbon',
    name: '분홍 리본',
    style: FrameStyle.ribbon,
    footprints: 10,
  ),
  CardFrame(
    id: 'frame_mint_check',
    name: '민트 체크',
    style: FrameStyle.check,
    footprints: 10,
  ),
  CardFrame(
    id: 'frame_starlight',
    name: '별빛',
    style: FrameStyle.stars,
    footprints: 15,
  ),
  CardFrame(
    id: 'frame_vines',
    name: '꽃 넝쿨',
    style: FrameStyle.vines,
    footprints: 15,
  ),
  CardFrame(
    id: 'frame_clouds',
    name: '구름',
    style: FrameStyle.clouds,
    footprints: 15,
  ),
  CardFrame(
    id: 'frame_rainbow',
    name: '무지개',
    style: FrameStyle.rainbow,
    footprints: 20,
  ),
];

PetAccessory? accessoryById(String? id) {
  for (final a in allAccessories) {
    if (a.id == id) return a;
  }
  return null;
}

CardFrame? cardFrameById(String? id) {
  for (final f in cardFrames) {
    if (f.id == id) return f;
  }
  return null;
}

/// 교환소에 보이는 것 (PRD 3.25): 카드 테두리 + 그림이 있는 발자국 한정 액세서리.
/// (id, 이름, 발자국 수)
List<({String id, String name, int footprints})> exchangeItems({
  Set<String> artReady = accessoryArtReady,
}) => [
  for (final a in petAccessories)
    if (a.footprints != null && artReady.contains(a.id))
      (id: a.id, name: a.name, footprints: a.footprints!),
  for (final f in cardFrames)
    (id: f.id, name: f.name, footprints: f.footprints),
];

/// 교환소 한정 소품 (Phase 5-5, PRD 3.25).
List<ShopItem> get exchangeProps => [
  for (final i in shopItems)
    if (i.footprints != null) i,
];

/// 교환소 아이템의 발자국 수. 교환소에 없는 id면 null.
int? exchangeCost(String id) =>
    accessoryById(id)?.footprints ??
    cardFrameById(id)?.footprints ??
    shopItemById(id)?.footprints;
