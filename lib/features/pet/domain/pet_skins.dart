/// 펫 색상 (PRD 3.8, Phase 3). 같은 그림의 털색만 바꾼 것이라 모든 단계에 있다.
/// id는 DB(보유 아이템·포인트 이력·pets.skin_id)에 저장되므로 바꾸지 않는다.
class PetSkin {
  const PetSkin({
    required this.id,
    required this.speciesId,
    required this.variant,
    required this.name,
  });

  final String id;
  final String speciesId;

  /// 그림 파일 이름에 붙는 말: `assets/pets/<species>/stage<N>_<variant>.png`.
  final String variant;

  /// 화면 읽기용 이름 (화면에는 글씨를 쓰지 않는다).
  final String name;
}

abstract final class PetSkinRules {
  /// 색상 하나 가격 (초기값).
  static const price = 150;
}

/// 계열마다 기본색 + 3색.
const petSkins = [
  PetSkin(id: 'cat_gray', speciesId: 'cat', variant: 'gray', name: '회색 줄무늬'),
  PetSkin(id: 'cat_black', speciesId: 'cat', variant: 'black', name: '까망'),
  PetSkin(id: 'cat_cream', speciesId: 'cat', variant: 'cream', name: '크림'),
  PetSkin(id: 'dog_white', speciesId: 'dog', variant: 'white', name: '흰둥이'),
  PetSkin(id: 'dog_choco', speciesId: 'dog', variant: 'choco', name: '초코'),
  PetSkin(id: 'dog_black', speciesId: 'dog', variant: 'black', name: '까망'),
  PetSkin(id: 'rabbit_gray', speciesId: 'rabbit', variant: 'gray', name: '회색'),
  PetSkin(
    id: 'rabbit_brown',
    speciesId: 'rabbit',
    variant: 'brown',
    name: '갈색',
  ),
  PetSkin(
    id: 'rabbit_black',
    speciesId: 'rabbit',
    variant: 'black',
    name: '까망',
  ),
  PetSkin(
    id: 'hamster_gray',
    speciesId: 'hamster',
    variant: 'gray',
    name: '회색',
  ),
  PetSkin(
    id: 'hamster_choco',
    speciesId: 'hamster',
    variant: 'choco',
    name: '초코',
  ),
  PetSkin(
    id: 'hamster_white',
    speciesId: 'hamster',
    variant: 'white',
    name: '하양',
  ),
  PetSkin(
    id: 'penguin_black',
    speciesId: 'penguin',
    variant: 'black',
    name: '까망',
  ),
  PetSkin(id: 'penguin_sky', speciesId: 'penguin', variant: 'sky', name: '하늘'),
  PetSkin(
    id: 'penguin_pink',
    speciesId: 'penguin',
    variant: 'pink',
    name: '분홍',
  ),
  PetSkin(id: 'fox_white', speciesId: 'fox', variant: 'white', name: '하양'),
  PetSkin(id: 'fox_silver', speciesId: 'fox', variant: 'silver', name: '은회색'),
  PetSkin(id: 'fox_choco', speciesId: 'fox', variant: 'choco', name: '초코'),
  PetSkin(id: 'chick_white', speciesId: 'chick', variant: 'white', name: '하양'),
  PetSkin(id: 'chick_brown', speciesId: 'chick', variant: 'brown', name: '갈색'),
  PetSkin(id: 'chick_gray', speciesId: 'chick', variant: 'gray', name: '회색'),
  PetSkin(id: 'bear_black', speciesId: 'bear', variant: 'black', name: '까망'),
  PetSkin(id: 'bear_white', speciesId: 'bear', variant: 'white', name: '하양'),
  PetSkin(id: 'bear_honey', speciesId: 'bear', variant: 'honey', name: '꿀색'),
  PetSkin(
    id: 'hedgehog_white',
    speciesId: 'hedgehog',
    variant: 'white',
    name: '하양',
  ),
  PetSkin(
    id: 'hedgehog_choco',
    speciesId: 'hedgehog',
    variant: 'choco',
    name: '초코',
  ),
  PetSkin(
    id: 'hedgehog_gray',
    speciesId: 'hedgehog',
    variant: 'gray',
    name: '회색',
  ),
];

PetSkin? skinById(String? id) {
  for (final s in petSkins) {
    if (s.id == id) return s;
  }
  return null;
}

List<PetSkin> skinsFor(String speciesId) =>
    petSkins.where((s) => s.speciesId == speciesId).toList();
