/// 먹이 3등급 (기획서 3.5, PRD 3.3). id는 DB(포인트 이력)에 저장되므로 바꾸지 않는다.
/// 가격·효과는 단계와 상관없이 같고, 메뉴 이름·그림만 활성 펫의 단계에 따라 바뀐다.
class FoodItem {
  const FoodItem({
    required this.id,
    required this.menu,
    required this.price,
    required this.hunger,
    required this.mood,
    required this.affection,
    this.tierId,
    this.themeName,
    this.themeId,
  });

  final String id;

  /// 테마 먹이의 등급 id (snack·special, PRD 3.31). 등급 먹이는 null(= 자기 id).
  final String? tierId;

  /// 테마 먹이 이름 (단계와 상관없이 같음).
  final String? themeName;

  /// 테마 먹이의 테마 (`ItemTheme.name`). 그 테마 방에서 먹이면 기분이 더 오른다.
  final String? themeId;

  /// 효과·반응·좋아하는 먹이에 쓰는 등급 id (basic·snack·special).
  String get tier => tierId ?? id;

  /// 테마 먹이인지.
  bool get isTheme => themeId != null;

  /// 단계별 메뉴 이름 [1단계, 2단계, 3단계].
  final List<String> menu;
  final int price;
  final int hunger;
  final int mood;

  /// 애정도 증가량. 기획서에 수치가 없어 초기값(조정 가능).
  final int affection;

  /// [stage] 단계의 메뉴 이름. 4단계 이상은 3단계 메뉴.
  String nameFor(int stage) =>
      themeName ?? menu[stage.clamp(1, menu.length) - 1];
}

const foods = [
  FoodItem(
    id: 'basic',
    menu: ['젖병', '기본 사료', '고급 사료'],
    price: 10,
    hunger: 20,
    mood: 5,
    affection: 5,
  ),
  FoodItem(
    id: 'snack',
    menu: ['과일 퓨레', '하트 쿠키', '마카롱'],
    price: 30,
    hunger: 10,
    mood: 15,
    affection: 5,
  ),
  FoodItem(
    id: 'special',
    menu: ['말랑 푸딩', '딸기 케이크', '특별 정식'],
    price: 100,
    hunger: 50,
    mood: 30,
    affection: 15,
  ),
];

/// 테마 먹이 (PRD 3.31, docs/ART_PROMPTS.md 23장). 일반 테마마다 간식급 40P·특별급 120P,
/// 효과는 그 등급과 같다. id는 DB(먹이 보관·포인트 이력·펫 이벤트)에 저장되므로 바꾸지 않는다.
/// 빵집·음악실·공방·욕실 먹이는 그 테마를 넣을 때 더한다.
const themeFoods = [
  _ThemeFood('food_waffle', '와플', 'cafe', snack: true),
  _ThemeFood('food_parfait', '딸기 파르페', 'cafe'),
  _ThemeFood('food_marshmallow', '구운 마시멜로', 'camping', snack: true),
  _ThemeFood('food_camp_stew', '캠핑 스튜', 'camping'),
  _ThemeFood('food_sweet_potato', '군고구마', 'winter', snack: true),
  _ThemeFood('food_cream_soup', '빵 그릇 수프', 'winter'),
  _ThemeFood('food_yakgwa', '약과', 'hanok', snack: true),
  _ThemeFood('food_hwajeon', '화전', 'hanok'),
  _ThemeFood('food_popsicle', '아이스캔디', 'summer', snack: true),
  _ThemeFood('food_hwachae', '수박화채', 'summer'),
  _ThemeFood('food_jelly', '알록달록 젤리', 'playroom', snack: true),
  _ThemeFood('food_cupcake_tower', '컵케이크 탑', 'playroom'),
  _ThemeFood('food_nut_cookie', '견과 쿠키', 'study', snack: true),
  _ThemeFood('food_pancakes', '팬케이크 탑', 'study'),
  _ThemeFood('food_berries', '산딸기 한 줌', 'greenhouse', snack: true),
  _ThemeFood('food_fruit_tart', '과일 타르트', 'greenhouse'),
  // 테마 3차 (Phase 6-2, PRD 3.34)
  _ThemeFood('food_croissant', '크루아상', 'bakery', snack: true),
  _ThemeFood('food_roll_cake', '딸기 롤케이크', 'bakery'),
  _ThemeFood('food_honey_tea', '꿀레몬 차', 'music', snack: true),
  _ThemeFood('food_honey_toast', '허니 토스트', 'music'),
  _ThemeFood('food_rice_ball', '주먹밥', 'workshop', snack: true),
  _ThemeFood('food_kimbap_box', '김밥 도시락', 'workshop'),
  _ThemeFood('food_banana_milk', '바나나우유', 'bathroom', snack: true),
  _ThemeFood('food_egg_sikhye', '달걀과 식혜', 'bathroom'),
];

/// 테마 먹이 하나. 효과는 [snack]이면 간식, 아니면 특별 등급을 따른다.
class _ThemeFood extends FoodItem {
  const _ThemeFood(String id, String name, String theme, {bool snack = false})
    : super(
        id: id,
        menu: const [],
        price: snack ? themeSnackPrice : themeSpecialPrice,
        hunger: snack ? 10 : 50,
        mood: snack ? 15 : 30,
        affection: snack ? 5 : 15,
        tierId: snack ? 'snack' : 'special',
        themeName: name,
        themeId: theme,
      );
}

const themeSnackPrice = 40;
const themeSpecialPrice = 120;

/// 그 테마 방(테마 배경 장착)에서 그 테마 먹이를 먹이면 더 오르는 기분 (PRD 3.31).
const themeRoomMoodBonus = 5;

/// 그림(`assets/food/<id>.png`)이 들어간 테마 먹이. 2026-12-29 24개 모두 들어왔다.
/// 새 테마 먹이는 그림이 오기 전까지 여기서 뺀다(상점에 보이지 않고, 이미 가진 것은 돌보기에 보임).
final themeFoodArt = {for (final f in themeFoods) f.id};

/// 상점에서 파는 테마 먹이 (그림이 있는 것만).
List<FoodItem> get themeFoodsOnSale => [
  for (final f in themeFoods)
    if (themeFoodArt.contains(f.id)) f,
];

/// 등급 먹이와 테마 먹이 모두.
const allFoods = [...foods, ...themeFoods];

FoodItem? foodById(String id) {
  for (final f in allFoods) {
    if (f.id == id) return f;
  }
  return null;
}

/// 등급 순서 (기본 0 · 간식 1 · 특별 2). 일기의 '가장 좋은 먹이'에 쓴다.
int tierRank(FoodItem food) => switch (food.tier) {
  'special' => 2,
  'snack' => 1,
  _ => 0,
};
