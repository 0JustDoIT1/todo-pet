/// 시작 계열 3종 (PRD 3.3·3.5). id는 DB와 그림 경로(`assets/pets/<id>/`)에 쓰이므로 바꾸지 않는다.
/// 펫은 동물을 참고한 오리지널 캐릭터라, 고를 때는 계열 이름 대신 기본 이름을 보여준다.
class PetSpecies {
  const PetSpecies(this.id, this.name, this.defaultName);

  final String id;

  /// 계열 이름 (다 자라면 닮는 동물).
  final String name;

  /// 펫을 고를 때 이름 칸에 미리 채우는 기본 이름. 사용자가 바꾼다.
  final String defaultName;
}

const starterSpecies = [
  PetSpecies('cat', '고양이', '냥이'),
  PetSpecies('dog', '강아지', '멍이'),
  PetSpecies('rabbit', '토끼', '토리'),
];

PetSpecies? speciesById(String id) {
  for (final s in starterSpecies) {
    if (s.id == id) return s;
  }
  return null;
}
