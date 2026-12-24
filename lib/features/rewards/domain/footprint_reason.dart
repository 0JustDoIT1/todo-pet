/// 발자국 증감 사유 (PRD 3.25). DB에는 이름 문자열로 저장한다.
enum FootprintReason {
  /// 주간 목표 달성 (주마다 한 번)
  weekly,

  /// 시작 미션 (미션마다 한 번)
  mission,

  /// 업적 (업적마다 한 번)
  achievement,

  /// 우정 레벨이 오름 (펫·레벨마다 한 번)
  friendLevel,

  /// 교환소에서 씀 (Phase 5-4)
  exchange,

  /// 뺀 아이템을 돌려줌 (2026-12-23 액세서리)
  refund,

  /// 주간 도전 (Phase 6, 주·종류마다 한 번)
  challenge,

  /// 테마 모음 완성 (Phase 6, 테마마다 한 번)
  themeSet,
}
