/// 펫 액세서리·내 펫 카드 테두리 (PRD 3.25·3.27, Phase 5-4). id는 DB(보유 아이템·
/// 포인트·발자국 이력·pets.accessory_id·card_frame_id)에 저장되므로 바꾸지 않는다.
/// 가격·발자국 수는 초기값.
library;

/// 액세서리가 놓이는 자리. 얼굴 위(안경 등)는 계열·칸마다 얼굴이 달라 쓰지 않는다.
enum AccessorySlot { head, neck }

class PetAccessory {
  const PetAccessory({
    required this.id,
    required this.name,
    required this.slot,
    this.price,
    this.footprints,
  }) : assert((price == null) != (footprints == null));

  final String id;
  final String name;
  final AccessorySlot slot;

  /// 포인트로 살 때 가격. 교환소 한정이면 null.
  final int? price;

  /// 교환소에서 바꿀 때 발자국 수. 포인트로 사면 null.
  final int? footprints;

  /// 그림 경로 `assets/accessories/<id>.png` (32×32, docs/ART_PROMPTS.md 16장).
  String get asset => 'assets/accessories/$id.png';
}

const petAccessories = [
  // 포인트 (상점 '펫' 탭 '액세서리')
  PetAccessory(
    id: 'acc_strawberry_cap',
    name: '딸기 꼭지 모자',
    slot: AccessorySlot.head,
    price: 150,
  ),
  PetAccessory(
    id: 'acc_pink_ribbon',
    name: '분홍 리본',
    slot: AccessorySlot.head,
    price: 150,
  ),
  PetAccessory(
    id: 'acc_daisy_crown',
    name: '데이지 화관',
    slot: AccessorySlot.head,
    price: 200,
  ),
  PetAccessory(
    id: 'acc_knit_beanie',
    name: '방울 니트 비니',
    slot: AccessorySlot.head,
    price: 250,
  ),
  PetAccessory(
    id: 'acc_straw_hat',
    name: '밀짚모자',
    slot: AccessorySlot.head,
    price: 300,
  ),
  PetAccessory(
    id: 'acc_red_scarf',
    name: '빨간 목도리',
    slot: AccessorySlot.neck,
    price: 200,
  ),
  PetAccessory(
    id: 'acc_bow_tie',
    name: '나비넥타이',
    slot: AccessorySlot.neck,
    price: 200,
  ),
  PetAccessory(
    id: 'acc_gold_crown',
    name: '작은 금관',
    slot: AccessorySlot.head,
    price: 400,
  ),
  // 교환소 한정 (발자국)
  PetAccessory(
    id: 'acc_acorn_cap',
    name: '도토리 모자',
    slot: AccessorySlot.head,
    footprints: 10,
  ),
  PetAccessory(
    id: 'acc_heart_locket',
    name: '하트 목걸이',
    slot: AccessorySlot.neck,
    footprints: 15,
  ),
  PetAccessory(
    id: 'acc_petal_collar',
    name: '꽃잎 깃',
    slot: AccessorySlot.neck,
    footprints: 20,
  ),
  PetAccessory(
    id: 'acc_star_hat',
    name: '별 고깔 모자',
    slot: AccessorySlot.head,
    footprints: 25,
  ),
];

/// 그림이 들어와 화면에 보여 줄 수 있는 액세서리. 그림이 오기 전에는 상점·교환소·
/// 내 펫 화면에 보이지 않는다 (PRD 3.27). 그림을 넣으면 id를 더한다.
const accessoryArtReady = <String>{};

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
  for (final a in petAccessories) {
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

/// 교환소 아이템의 발자국 수. 교환소에 없는 id면 null.
int? exchangeCost(String id) =>
    accessoryById(id)?.footprints ?? cardFrameById(id)?.footprints;
