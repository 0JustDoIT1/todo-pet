import 'limited_rules.dart';

/// 상점 아이템 종류 (PRD 3.8). DB `owned_items.kind`에 문자열로 저장한다.
/// 액세서리·카드 테두리는 Phase 5-4 (PRD 3.25·3.27).
enum ItemKind { background, prop, skin, accessory, frame, trail, aura, bubble }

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
  greenhouse('온실'),
  // 테마 3차 (Phase 6-2, PRD 3.34)
  bakery('빵집'),
  music('음악실'),
  workshop('공방'),
  bathroom('욕실');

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
    this.limited,
    this.footprints,
  });

  /// 계절·기념일 테마 (PRD 3.28). 늘 팔고, 그 기간에는 꾸미기 탭 맨 앞에 나온다.
  final LimitedPeriod? limited;

  /// 교환소 한정 (PRD 3.25). 있으면 포인트로 못 사고 발자국으로만 바꾼다.
  final int? footprints;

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
  // 일반 테마 소품 8개 채우기 (Phase 6-2, PRD 3.34, docs/ART_PROMPTS.md 21장)
  ShopItem(
    id: 'prop_coffee_grinder',
    kind: ItemKind.prop,
    name: '핸드밀',
    price: 80,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_latte_cup',
    kind: ItemKind.prop,
    name: '큰 라테 잔',
    price: 80,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_menu_board',
    kind: ItemKind.prop,
    name: '입간판',
    price: 100,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_cafe_chair',
    kind: ItemKind.prop,
    name: '카페 의자',
    price: 120,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_pastry_case',
    kind: ItemKind.prop,
    name: '디저트 진열장',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.cafe,
  ),
  ShopItem(
    id: 'prop_camp_kettle',
    kind: ItemKind.prop,
    name: '캠핑 주전자',
    price: 80,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_cooler_box',
    kind: ItemKind.prop,
    name: '아이스박스',
    price: 100,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_sleeping_bag',
    kind: ItemKind.prop,
    name: '침낭',
    price: 120,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_camp_lantern',
    kind: ItemKind.prop,
    name: '캠핑 랜턴',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.camping,
  ),
  ShopItem(
    id: 'prop_firewood',
    kind: ItemKind.prop,
    name: '장작 더미',
    price: 80,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_snowman_plush',
    kind: ItemKind.prop,
    name: '눈사람 인형',
    price: 100,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_knit_cushion',
    kind: ItemKind.prop,
    name: '뜨개 방석',
    price: 100,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_grandfather_clock',
    kind: ItemKind.prop,
    name: '괘종시계',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_rocking_chair',
    kind: ItemKind.prop,
    name: '흔들의자',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.winter,
  ),
  ShopItem(
    id: 'prop_paengi',
    kind: ItemKind.prop,
    name: '전통 팽이',
    price: 80,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_hanok_cushion',
    kind: ItemKind.prop,
    name: '꽃무늬 방석',
    price: 100,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_hanji_lamp',
    kind: ItemKind.prop,
    name: '한지 등',
    price: 120,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_brazier',
    kind: ItemKind.prop,
    name: '화로',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_folding_screen',
    kind: ItemKind.prop,
    name: '병풍',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.hanok,
  ),
  ShopItem(
    id: 'prop_sand_bucket',
    kind: ItemKind.prop,
    name: '모래 양동이',
    price: 80,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_bamboo_pillow',
    kind: ItemKind.prop,
    name: '죽부인',
    price: 100,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_parasol',
    kind: ItemKind.prop,
    name: '파라솔',
    price: 120,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_hammock',
    kind: ItemKind.prop,
    name: '해먹',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_kiddie_pool',
    kind: ItemKind.prop,
    name: '물놀이 풀',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.summer,
  ),
  ShopItem(
    id: 'prop_crayon_box',
    kind: ItemKind.prop,
    name: '크레용 통',
    price: 80,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_toy_car',
    kind: ItemKind.prop,
    name: '장난감 자동차',
    price: 80,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_play_tent',
    kind: ItemKind.prop,
    name: '놀이 텐트',
    price: 120,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_trampoline',
    kind: ItemKind.prop,
    name: '미니 트램펄린',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_rocking_horse',
    kind: ItemKind.prop,
    name: '흔들 목마',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.playroom,
  ),
  ShopItem(
    id: 'prop_paper_ball',
    kind: ItemKind.prop,
    name: '구긴 종이공',
    price: 80,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_typewriter',
    kind: ItemKind.prop,
    name: '타자기',
    price: 100,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_reading_cushion',
    kind: ItemKind.prop,
    name: '독서 쿠션',
    price: 100,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_globe',
    kind: ItemKind.prop,
    name: '지구본',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_library_ladder',
    kind: ItemKind.prop,
    name: '서재 사다리',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.study,
  ),
  ShopItem(
    id: 'prop_seed_packets',
    kind: ItemKind.prop,
    name: '씨앗 봉투 바구니',
    price: 80,
    theme: ItemTheme.greenhouse,
  ),
  ShopItem(
    id: 'prop_tall_cactus',
    kind: ItemKind.prop,
    name: '큰 선인장 화분',
    price: 100,
    theme: ItemTheme.greenhouse,
  ),
  ShopItem(
    id: 'prop_hose_reel',
    kind: ItemKind.prop,
    name: '호스 릴',
    price: 120,
    theme: ItemTheme.greenhouse,
  ),
  ShopItem(
    id: 'prop_bird_bath',
    kind: ItemKind.prop,
    name: '새 물그릇',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.greenhouse,
  ),
  ShopItem(
    id: 'prop_wheelbarrow',
    kind: ItemKind.prop,
    name: '정원 수레',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.greenhouse,
  ),
  // 테마 3차 (Phase 6-2, PRD 3.34, docs/ART_PROMPTS.md 20장)
  ShopItem(
    id: 'bg_bakery',
    kind: ItemKind.background,
    name: '빵집',
    price: 300,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_bread_basket',
    kind: ItemKind.prop,
    name: '빵 바구니',
    price: 80,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_rolling_pin',
    kind: ItemKind.prop,
    name: '밀대',
    price: 80,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_paper_bag',
    kind: ItemKind.prop,
    name: '큰 종이봉투',
    price: 100,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_cookie_jar',
    kind: ItemKind.prop,
    name: '쿠키 단지',
    price: 100,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_bread_cushion',
    kind: ItemKind.prop,
    name: '식빵 쿠션',
    price: 120,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_bakery_stool',
    kind: ItemKind.prop,
    name: '동그란 빵집 의자',
    price: 120,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_cake_stand',
    kind: ItemKind.prop,
    name: '케이크 진열대',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'prop_oven',
    kind: ItemKind.prop,
    name: '화덕 오븐',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.bakery,
  ),
  ShopItem(
    id: 'bg_music',
    kind: ItemKind.background,
    name: '음악실',
    price: 500,
    rarity: ItemRarity.rare,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_sheet_music',
    kind: ItemKind.prop,
    name: '악보 더미',
    price: 80,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_tambourine',
    kind: ItemKind.prop,
    name: '탬버린',
    price: 80,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_metronome',
    kind: ItemKind.prop,
    name: '메트로놈',
    price: 80,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_drum',
    kind: ItemKind.prop,
    name: '작은 북',
    price: 100,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_guitar_case',
    kind: ItemKind.prop,
    name: '기타 케이스',
    price: 120,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_piano_bench',
    kind: ItemKind.prop,
    name: '피아노 의자',
    price: 120,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_speaker',
    kind: ItemKind.prop,
    name: '스피커',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'prop_piano',
    kind: ItemKind.prop,
    name: '작은 피아노',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.music,
  ),
  ShopItem(
    id: 'bg_workshop',
    kind: ItemKind.background,
    name: '공방',
    price: 300,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_clay_pots',
    kind: ItemKind.prop,
    name: '토기 화분들',
    price: 80,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_paint_cans',
    kind: ItemKind.prop,
    name: '페인트 통',
    price: 80,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_wooden_top',
    kind: ItemKind.prop,
    name: '나무 팽이',
    price: 80,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_wood_crate',
    kind: ItemKind.prop,
    name: '나무 상자',
    price: 100,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_easel',
    kind: ItemKind.prop,
    name: '이젤',
    price: 100,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_work_stool',
    kind: ItemKind.prop,
    name: '작업 의자',
    price: 120,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_pottery_wheel',
    kind: ItemKind.prop,
    name: '물레',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'prop_kiln',
    kind: ItemKind.prop,
    name: '도자기 가마',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.workshop,
  ),
  ShopItem(
    id: 'bg_bathroom',
    kind: ItemKind.background,
    name: '욕실',
    price: 500,
    rarity: ItemRarity.rare,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_rubber_duck',
    kind: ItemKind.prop,
    name: '고무 오리',
    price: 80,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_soap_dish',
    kind: ItemKind.prop,
    name: '비누 받침',
    price: 80,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_bath_salts',
    kind: ItemKind.prop,
    name: '입욕제 병',
    price: 80,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_bath_stool',
    kind: ItemKind.prop,
    name: '목욕 의자',
    price: 100,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_bath_mat',
    kind: ItemKind.prop,
    name: '발매트',
    price: 100,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_towel_basket',
    kind: ItemKind.prop,
    name: '수건 바구니',
    price: 120,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_washbasin',
    kind: ItemKind.prop,
    name: '물 대야',
    price: 200,
    rarity: ItemRarity.rare,
    theme: ItemTheme.bathroom,
  ),
  ShopItem(
    id: 'prop_bathtub',
    kind: ItemKind.prop,
    name: '욕조',
    price: 250,
    rarity: ItemRarity.rare,
    theme: ItemTheme.bathroom,
  ),
  // 계절·기념일 테마 소품 (Phase 5-5, PRD 3.28, docs/ART_PROMPTS.md 17장)
  ShopItem(
    id: 'prop_tulips',
    kind: ItemKind.prop,
    name: '튤립 화분',
    price: 150,
    limited: LimitedPeriod.spring,
  ),
  ShopItem(
    id: 'prop_picnic_mat',
    kind: ItemKind.prop,
    name: '피크닉 매트',
    price: 180,
    limited: LimitedPeriod.spring,
  ),
  ShopItem(
    id: 'prop_bingsu',
    kind: ItemKind.prop,
    name: '팥빙수',
    price: 150,
    limited: LimitedPeriod.summer,
  ),
  ShopItem(
    id: 'prop_beach_ball',
    kind: ItemKind.prop,
    name: '비치볼',
    price: 120,
    limited: LimitedPeriod.summer,
  ),
  ShopItem(
    id: 'prop_leaf_pile',
    kind: ItemKind.prop,
    name: '낙엽 더미',
    price: 150,
    limited: LimitedPeriod.autumn,
  ),
  ShopItem(
    id: 'prop_pumpkins',
    kind: ItemKind.prop,
    name: '호박 바구니',
    price: 180,
    limited: LimitedPeriod.autumn,
  ),
  ShopItem(
    id: 'prop_tangerines',
    kind: ItemKind.prop,
    name: '귤 바구니',
    price: 150,
    limited: LimitedPeriod.winter,
  ),
  ShopItem(
    id: 'prop_snow_cushion',
    kind: ItemKind.prop,
    name: '눈꽃 방석',
    price: 180,
    limited: LimitedPeriod.winter,
  ),
  ShopItem(
    id: 'prop_bokjumeoni',
    kind: ItemKind.prop,
    name: '복주머니',
    price: 150,
    limited: LimitedPeriod.seollal,
  ),
  ShopItem(
    id: 'prop_yut',
    kind: ItemKind.prop,
    name: '윷놀이',
    price: 180,
    limited: LimitedPeriod.seollal,
  ),
  ShopItem(
    id: 'prop_songpyeon',
    kind: ItemKind.prop,
    name: '송편 접시',
    price: 150,
    limited: LimitedPeriod.chuseok,
  ),
  ShopItem(
    id: 'prop_moon_lantern',
    kind: ItemKind.prop,
    name: '보름달 등',
    price: 200,
    limited: LimitedPeriod.chuseok,
  ),
  ShopItem(
    id: 'prop_xmas_tree',
    kind: ItemKind.prop,
    name: '작은 트리',
    price: 200,
    limited: LimitedPeriod.christmas,
  ),
  ShopItem(
    id: 'prop_gift_box',
    kind: ItemKind.prop,
    name: '선물 상자',
    price: 150,
    limited: LimitedPeriod.christmas,
  ),
  // 교환소 한정 소품 (Phase 5-5, PRD 3.25). 포인트 가격 없음(0), 발자국으로만.
  ShopItem(
    id: 'prop_star_lamp',
    kind: ItemKind.prop,
    name: '별 무드등',
    price: 0,
    footprints: 20,
  ),
  ShopItem(
    id: 'prop_paw_rug',
    kind: ItemKind.prop,
    name: '발자국 러그',
    price: 0,
    footprints: 25,
  ),
  ShopItem(
    id: 'prop_pet_house',
    kind: ItemKind.prop,
    name: '펫 미니 하우스',
    price: 0,
    footprints: 30,
  ),
];

/// 일반 테마 아이템인지 (계절·기념일 테마·교환소가 아님).
bool _regular(ShopItem i) => i.limited == null && i.footprints == null;

/// 계절·기념일 테마 순서 (PRD 3.28): [now]에 해당하는 기간(기념일 먼저)이 앞, 나머지는 그 뒤.
/// 늘 살 수 있고 표시는 없다. 순서만 지금 계절을 앞에 둔다.
List<LimitedPeriod> seasonThemesOrdered(DateTime now) {
  final open = LimitedRules.open(now);
  return [
    ...open,
    for (final p in LimitedPeriod.values)
      if (!open.contains(p)) p,
  ];
}

/// [period] 계절·기념일 테마의 소품·배경.
List<ShopItem> seasonItems(LimitedPeriod period) => [
  for (final i in shopItems)
    if (i.limited == period) i,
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
    if (shopItems.any((i) => _regular(i) && i.kind == kind && i.theme == t))
      (
        t,
        [
          for (final i in shopItems)
            if (_regular(i) && i.kind == kind && i.theme == t) i,
        ],
      ),
];

ShopItem? shopItemById(String id) {
  for (final i in shopItems) {
    if (i.id == id) return i;
  }
  return null;
}

/// 프리즈 (예전 PRD 3.6, 2026-12-18 판매 중단). 이미 쓴 날은 출석 스트릭에 그대로 남고,
/// 쓰지 않고 남은 것은 한 번만 포인트로 돌려준다. 남은 개수 = 구매 이력 수 − 사용한 날 수.
abstract final class FreezeRules {
  static const itemId = 'freeze';
  static const refundId = 'freeze_refund';
  static const price = 50;

  static int owned({required int bought, required int used}) => bought - used;
}

/// 배경 이름. 기본 방도 포함한다.
String? backgroundName(String id) =>
    id == defaultBackgroundId ? '기본 방' : shopItemById(id)?.name;
