/// 내 펫 카드 테두리·교환소 (PRD 3.25). id는 DB(보유 아이템·발자국 이력·
/// pets.card_frame_id)에 저장되므로 바꾸지 않는다. 발자국 수는 초기값.
/// 액세서리는 2026-12-23에 빼고 펫 꾸밈(pet_flair.dart)으로 바꿨다.
library;

import 'pet_flair.dart';
import 'shop_items.dart';

/// 카드 테두리 무늬. 그림 파일 없이 앱이 그린다.
enum FrameStyle { ribbon, check, stars, vines, clouds, rainbow, picnic, night }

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
  // Phase 6 (PRD 3.34)
  CardFrame(
    id: 'frame_picnic',
    name: '피크닉 체크',
    style: FrameStyle.picnic,
    footprints: 10,
  ),
  CardFrame(
    id: 'frame_night',
    name: '별밤 금빛',
    style: FrameStyle.night,
    footprints: 20,
  ),
];

CardFrame? cardFrameById(String? id) {
  for (final f in cardFrames) {
    if (f.id == id) return f;
  }
  return null;
}

/// 교환소에 보이는 카드 테두리 (PRD 3.25). (id, 이름, 발자국 수)
List<({String id, String name, int footprints})> exchangeItems() => [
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
    cardFrameById(id)?.footprints ??
    flairById(id)?.footprints ??
    shopItemById(id)?.footprints;
