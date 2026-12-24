/// 펫 이벤트 종류 (PRD 3.13). 이름이 DB에 저장되므로 바꾸지 않는다.
enum PetEventKind {
  /// 함께하기 시작함(온보딩·입양). value 없음
  adopted,

  /// 단계가 오름. value = 오른 단계
  grew,

  /// 좋아하는 먹이를 알게 됨. value = 먹이 등급 id
  foundFood,

  /// 좋아하는 방을 알게 됨. value = 배경 id
  foundBackground,

  /// 좋아하는 할일 카테고리를 알게 됨 (Phase 4, PRD 3.12). value = 카테고리 id
  foundCategory,

  /// 먹이를 먹음. value = 먹이 등급 id (포인트 이력에는 어느 펫이 먹었는지 없어서 따로 남긴다)
  fed,

  /// 단짝 보상 단계에 오름 (Phase 3). value = 1 친한 친구, 2 단짝
  bonded,

  /// 우정 레벨이 오름 (Phase 5, PRD 3.7). value = 오른 레벨 (1~10)
  friendLevel,

  /// 오늘 할 일을 모두 끝내 축하 모션을 보냄 (Phase 4, PRD 3.18). value 없음.
  /// 하루 한 번만 보내려고 남긴다(앱을 다시 켜도). 일기 문장에는 쓰지 않는다.
  celebrated,

  /// 생활 리듬에 맞춰 생활 시간대가 바뀜 (Phase 5, PRD 3.26). value = LifeTime 이름
  lifeTimeChanged,

  /// 테마 방에서 지냄 (Phase 6, PRD 3.33). value = ItemTheme 이름. 펫·날짜마다 한 번
  roomTheme,
}
