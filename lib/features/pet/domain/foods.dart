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
  });

  final String id;

  /// 단계별 메뉴 이름 [1단계, 2단계, 3단계].
  final List<String> menu;
  final int price;
  final int hunger;
  final int mood;

  /// 애정도 증가량. 기획서에 수치가 없어 초기값(조정 가능).
  final int affection;

  /// [stage] 단계의 메뉴 이름. 4단계 이상은 3단계 메뉴.
  String nameFor(int stage) => menu[stage.clamp(1, menu.length) - 1];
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

FoodItem? foodById(String id) {
  for (final f in foods) {
    if (f.id == id) return f;
  }
  return null;
}
