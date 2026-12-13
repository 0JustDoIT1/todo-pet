/// 돈으로 파는 상품 (Phase 4, PRD 3.20). id는 Google Play·RevenueCat 상품 id와 같아야 한다.
/// 가격은 스토어가 정한 값을 보여 주고, 불러오지 못하면 [defaultPrice]를 보여 준다.
class PointPack {
  const PointPack(this.id, this.points, this.defaultPrice);

  final String id;
  final int points;

  /// 초기값 가격 표시 (스토어 가격을 못 불러왔을 때).
  final String defaultPrice;
}

/// 포인트 묶음 (초기값). 많이 살수록 보너스가 붙는다.
const pointPacks = [
  PointPack('points_500', 500, '1,200원'),
  PointPack('points_1500', 1500, '3,300원'),
  PointPack('points_3300', 3300, '6,600원'),
  PointPack('points_7000', 7000, '12,000원'),
];

/// 광고 제거 (한 번 사면 계속).
const removeAdsProductId = 'remove_ads';
const removeAdsDefaultPrice = '3,300원';

/// RevenueCat 대시보드에서 광고 제거 상품에 붙이는 권한(entitlement) id.
const removeAdsEntitlement = 'no_ads';

PointPack? pointPackById(String id) {
  for (final p in pointPacks) {
    if (p.id == id) return p;
  }
  return null;
}

/// 스토어에 남은 결제 1건.
class StorePurchase {
  const StorePurchase({required this.id, required this.productId});

  /// 결제 번호 (스토어 거래 id). 같은 번호는 한 번만 지급한다.
  final String id;
  final String productId;
}

/// 스토어에서 읽은 구매 상태: 지금까지의 일회성 결제들과 광고 제거 여부.
class StoreSnapshot {
  const StoreSnapshot({this.purchases = const [], this.adsRemoved = false});

  final List<StorePurchase> purchases;
  final bool adsRemoved;
}
