/// 포인트 이력 사유 (PRD 3.2).
/// item: 배경·소품·프리즈 구매 (Phase 2, 무엇을 샀는지는 itemId).
/// purchase: 돈으로 산 포인트 (Phase 4, PRD 3.20, 상품 id는 itemId, 결제 번호는 purchaseId).
/// refund: 판매를 멈춘 아이템을 포인트로 돌려줌 (프리즈, 2026-12-18, itemId는 [FreezeRules.refundId]).
/// 이름이 DB에 저장되므로 바꾸지 않는다.
enum PointReason { completion, cancel, food, adoption, item, purchase, refund }
