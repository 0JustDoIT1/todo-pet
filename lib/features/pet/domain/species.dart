/// 펫 계열 (PRD 3.3·3.5). id는 DB와 그림 경로(`assets/pets/<id>/`)에 쓰이므로 바꾸지 않는다.
/// 펫은 동물을 참고한 오리지널 캐릭터라, 고를 때는 계열 이름 대신 기본 이름을 보여준다.
class PetSpecies {
  const PetSpecies(
    this.id,
    this.name,
    this.defaultName, {
    this.shopOnly = false,
  });

  final String id;

  /// 계열 이름 (다 자라면 닮는 동물).
  final String name;

  /// 펫을 고를 때 이름 칸에 미리 채우는 기본 이름. 사용자가 바꾼다.
  final String defaultName;

  /// 상점에서만 입양하는 새 펫 (Phase 3). 온보딩에서는 고를 수 없다.
  final bool shopOnly;
}

/// 시작 계열 3종. 온보딩에서 고른다.
const starterSpecies = [
  PetSpecies('cat', '고양이', '냥이'),
  PetSpecies('dog', '강아지', '멍이'),
  PetSpecies('rabbit', '토끼', '토리'),
];

/// 새 펫 (F19, Phase 3). 상점에서만 입양한다.
const shopSpecies = [
  PetSpecies('hamster', '햄스터', '햄찌', shopOnly: true),
  PetSpecies('penguin', '펭귄', '펭이', shopOnly: true),
  // F26 새 펫 (Phase 4).
  PetSpecies('fox', '여우', '여울', shopOnly: true),
  PetSpecies('chick', '병아리', '삐약', shopOnly: true),
  PetSpecies('bear', '곰', '곰곰', shopOnly: true),
  PetSpecies('hedgehog', '고슴도치', '도치', shopOnly: true),
];

const allSpecies = [...starterSpecies, ...shopSpecies];

PetSpecies? speciesById(String id) {
  for (final s in allSpecies) {
    if (s.id == id) return s;
  }
  return null;
}
