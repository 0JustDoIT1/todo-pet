/// 상점 아이템 종류 (PRD 3.8). DB `owned_items.kind`에 문자열로 저장한다.
/// 액세서리·카드 테두리는 Phase 5-4 (PRD 3.25·3.27).
enum ItemKind { background, prop, skin, accessory, frame }

/// 아이템 등급 (PRD 3.8, Phase 3). 모양과 가격만 다르고 효과는 같다.
enum ItemRarity { common, rare, epic }

/// 아이템 테마 (PRD 3.8, Phase 4). 상점에서 묶어 보여 줄 뿐 효과는 없다.
enum ItemTheme {
  basic('기본'),
  cafe('카페'),
  camping('캠핑'),
  winter('겨울 오두막'),
  hanok('한옥'),
  summer('피서'),
  playroom('놀이방'),
  study('서재'),
  greenhouse('온실');

  const ItemTheme(this.label);

  final String label;
}

/// 배경·소품 (PRD 3.8). id는 DB(보유 아이템·포인트 이력)에 저장되므로 바꾸지 않는다.
/// 가격은 초기값(조정 가능).
class ShopItem {
  const ShopItem({
    required this.id,
    required this.kind,
    required this.name,
    required this.price,
    this.rarity = ItemRarity.common,
    this.theme = ItemTheme.basic,
  });

  final String id;
  final ItemKind kind;
  final String name;
  final int price;
  final ItemRarity rarity;
  final ItemTheme theme;
}

/// 처음부터 장착된 무료 배경. 보유 목록에 넣지 않는다.
const defaultBackgroundId = 'bg_default';

const shopItems = [
  ShopItem(id: 'bg_mint', kind: ItemKind.background, name: '민트 방', price: 200),
  ShopItem(id: 'bg_garden', kind: ItemKind.background, name: '정원', price: 250),
  ShopItem(id: 'bg_night', kind: ItemKind.background, name: '별밤 방', price: 300),
  ShopItem(id: 'prop_cushion', kind: ItemKind.prop, name: '방석', price: 60),
  ShopItem(id: 'prop_plant', kind: ItemKind.prop, name: '화분', price: 80),
  ShopItem(id: 'prop_ball', kind: ItemKind.prop, name: '장난감 공', price: 100),
  ShopItem(id: 'prop_lamp', kind: ItemKind.prop, name: '스탠드 조명', price: 120),
  // 희귀·에픽 (Phase 3)
  ShopItem(
    id: 'bg_sakura',
    kind: ItemKind.background,
    name: '벚꽃 방',
    price: 500,
    rarity: ItemRarity.rare,
  ),
  ShopItem(
    id: 'bg_beach',
    kind: ItemKind.background,
    name: '바닷가 테라스',
    price: 500,
    rarity: ItemRarity.rare,
  ),
  ShopItem(
    id: 'bg_cloud',
    kind: ItemKind.background,
    name: '구름 위 방',
    price: 1000,
    rarity: ItemRarity.epic,
  ),
  ShopItem(
    id: 'prop_tent',
    kind: ItemKind.prop,
    name: '작은 텐트',
    price: 300,
    rarity: ItemRarity.rare,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_aquarium',
    kind: ItemKind.prop,
    name: '어항',
    price: 250,
    rarity: ItemRarity.rare,
  ),
  ShopItem(
    id: 'prop_musicbox',
    kind: ItemKind.prop,
    name: '오르골',
    price: 200,
    rarity: ItemRarity.rare,
  ),
  // 테마 아이템 (Phase 4, PRD 3.8). 가격은 초기값.
  ShopItem(
    id: 'bg_cafe',
    kind: ItemKind.background,
    name: '카페 창가',
    price: 300,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_coffee_sack',
    kind: ItemKind.prop,
    name: '원두 자루',
    price: 80,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_cafe_table',
    kind: ItemKind.prop,
    name: '원목 테이블과 머그',
    price: 120,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_rattan_bed',
    kind: ItemKind.prop,
    name: '라탄 바구니 쿠션',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'bg_camp',
    kind: ItemKind.background,
    name: '숲속 캠핑장',
    price: 500,
    rarity: ItemRarity.rare,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_campfire',
    kind: ItemKind.prop,
    name: '모닥불',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_log_stool',
    kind: ItemKind.prop,
    name: '통나무 의자',
    price: 100,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_pinecones',
    kind: ItemKind.prop,
    name: '솔방울 더미',
    price: 80,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'bg_cabin',
    kind: ItemKind.background,
    name: '겨울 오두막',
    price: 300,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_yarn_basket',
    kind: ItemKind.prop,
    name: '털실 바구니',
    price: 100,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_blanket',
    kind: ItemKind.prop,
    name: '체크 담요',
    price: 120,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_stove',
    kind: ItemKind.prop,
    name: '무쇠 난로',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'bg_hanok',
    kind: ItemKind.background,
    name: '한옥 방',
    price: 500,
    rarity: ItemRarity.rare,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_tea_table',
    kind: ItemKind.prop,
    name: '찻상과 다기',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_jar',
    kind: ItemKind.prop,
    name: '항아리',
    price: 100,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_jegi',
    kind: ItemKind.prop,
    name: '제기',
    price: 80,
    theme: ItemTheme.hanok,
  ),
  // 테마 2차 (PRD 3.8)
  ShopItem(
    id: 'bg_valley',
    kind: ItemKind.background,
    name: '계곡 평상',
    price: 500,
    rarity: ItemRarity.rare,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_watermelon',
    kind: ItemKind.prop,
    name: '수박',
    price: 80,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_swim_ring',
    kind: ItemKind.prop,
    name: '물놀이 튜브',
    price: 100,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_fan',
    kind: ItemKind.prop,
    name: '선풍기',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'bg_playroom',
    kind: ItemKind.background,
    name: '놀이방',
    price: 300,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_slide',
    kind: ItemKind.prop,
    name: '미끄럼틀',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_ball_pit',
    kind: ItemKind.prop,
    name: '볼풀',
    price: 120,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_blocks',
    kind: ItemKind.prop,
    name: '블록',
    price: 80,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'bg_study',
    kind: ItemKind.background,
    name: '서재',
    price: 300,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_beanbag',
    kind: ItemKind.prop,
    name: '빈백 소파',
    price: 120,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_books',
    kind: ItemKind.prop,
    name: '책 더미',
    price: 80,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_record_player',
    kind: ItemKind.prop,
    name: '레코드 플레이어',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'bg_greenhouse',
    kind: ItemKind.background,
    name: '유리 온실',
    price: 500,
    rarity: ItemRarity.rare,
    theme: ItemTheme.greenhouse,
  ),
  ShopItem(
    id: 'prop_watering_can',
    kind: ItemKind.prop,
    name: '물뿌리개',
    price: 100,
    theme: ItemTheme.greenhouse,
  ),
  ShopItem(
    id: 'prop_flower_basket',
    kind: ItemKind.prop,
    name: '꽃 바구니',
    price: 80,
    theme: ItemTheme.greenhouse,
  ),
  ShopItem(
    id: 'prop_garden_bench',
    kind: ItemKind.prop,
    name: '정원 벤치',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.greenhouse,
  ),
];

/// 기본 방을 포함한 모든 배경 id (취향 후보, PRD 3.12).
List<String> get allBackgroundIds => [
  defaultBackgroundId,
  for (final i in shopItems)
    if (i.kind == ItemKind.background) i.id,
];

/// [kind] 아이템을 테마 순서대로 묶는다. 아이템이 없는 테마는 뺀다 (PRD 3.8).
List<(ItemTheme, List<ShopItem>)> itemsByTheme(ItemKind kind) => [
  for (final t in ItemTheme.values)
    if (shopItems.any((i) => i.kind == kind && i.theme == t))
      (
        t,
        [
          for (final i in shopItems)
            if (i.kind == kind && i.theme == t) i,
        ],
      ),
];

ShopItem? shopItemById(String id) {
  for (final i in shopItems) {
    if (i.id == id) return i;
  }
  return null;
}

/// 프리즈 (PRD 3.6). 보유 개수는 저장하지 않고 구매 이력 수 − 사용한 날 수로 계산한다.
abstract final class FreezeRules {
  static const itemId = 'freeze';
  static const price = 50;
  static const maxOwned = 2;

  static int owned({required int bought, required int used}) => bought - used;

  static bool canBuy({required int owned}) => owned < maxOwned;
}

/// 배경 이름. 기본 방도 포함한다.
String? backgroundName(String id) =>
    id == defaultBackgroundId ? '기본 방' : shopItemById(id)?.name;
