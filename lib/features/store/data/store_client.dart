import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../domain/store_products.dart';

/// 결제 결과.
sealed class BuyResult {
  const BuyResult();
}

/// 결제됨. [snapshot]은 결제 뒤 스토어 상태.
class BuyDone extends BuyResult {
  const BuyDone(this.snapshot);
  final StoreSnapshot snapshot;
}

/// 사용자가 취소함.
class BuyCancelled extends BuyResult {
  const BuyCancelled();
}

/// 결제하지 못함 (스토어 연결 실패, 키 없음 등).
class BuyFailed extends BuyResult {
  const BuyFailed();
}

/// 스토어 결제 (PRD 3.20). 테스트에서는 가짜로 바꾼다.
abstract interface class StoreClient {
  /// 결제를 쓸 수 있는지 (키가 있고 스토어에 연결됨).
  Future<bool> get available;

  /// 상품 id별 스토어 가격 표시. 못 불러오면 빈 맵.
  Future<Map<String, String>> prices();

  Future<BuyResult> buy(String productId);

  /// 지금 스토어 상태 (앱을 켤 때 못 받은 포인트를 채우는 데 쓴다).
  Future<StoreSnapshot?> snapshot();

  /// 구매 복원 (다시 설치·다른 기기). 스토어 계정의 구매를 다시 읽는다.
  Future<StoreSnapshot?> restore();
}

/// RevenueCat(purchases_flutter)으로 결제한다. 영수증 검증은 RevenueCat이 한다.
/// 공개 SDK 키는 `--dart-define=REVENUECAT_ANDROID_KEY=...`로 넘긴다. 없으면 결제를 끈다.
class RevenueCatStoreClient implements StoreClient {
  static const _androidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');

  Future<bool>? _ready;

  Future<bool> _init() => _ready ??= () async {
    if (kIsWeb || !Platform.isAndroid || _androidKey.isEmpty) return false;
    try {
      await Purchases.configure(PurchasesConfiguration(_androidKey));
      return true;
    } catch (e) {
      debugPrint('결제 준비 실패: ${e.runtimeType}');
      return false;
    }
  }();

  @override
  Future<bool> get available => _init();

  static List<String> get _ids => [
    for (final p in pointPacks) p.id,
    removeAdsProductId,
  ];

  @override
  Future<Map<String, String>> prices() async {
    if (!await _init()) return const {};
    try {
      final products = await Purchases.getProducts(
        _ids,
        productCategory: ProductCategory.nonSubscription,
      );
      return {for (final p in products) p.identifier: p.priceString};
    } catch (e) {
      debugPrint('상품 불러오기 실패: ${e.runtimeType}');
      return const {};
    }
  }

  @override
  Future<BuyResult> buy(String productId) async {
    if (!await _init()) return const BuyFailed();
    try {
      final products = await Purchases.getProducts([
        productId,
      ], productCategory: ProductCategory.nonSubscription);
      if (products.isEmpty) return const BuyFailed();
      final result = await Purchases.purchase(
        PurchaseParams.storeProduct(products.first),
      );
      return BuyDone(_toSnapshot(result.customerInfo));
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return const BuyCancelled();
      }
      debugPrint('결제 실패: ${code.name}');
      return const BuyFailed();
    }
  }

  @override
  Future<StoreSnapshot?> snapshot() async {
    if (!await _init()) return null;
    try {
      return _toSnapshot(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('구매 정보 읽기 실패: ${e.runtimeType}');
      return null;
    }
  }

  @override
  Future<StoreSnapshot?> restore() async {
    if (!await _init()) return null;
    try {
      return _toSnapshot(await Purchases.restorePurchases());
    } catch (e) {
      debugPrint('구매 복원 실패: ${e.runtimeType}');
      return null;
    }
  }

  static StoreSnapshot _toSnapshot(CustomerInfo info) => StoreSnapshot(
    purchases: [
      for (final t in info.nonSubscriptionTransactions)
        if (t.transactionIdentifier.isNotEmpty)
          StorePurchase(
            id: t.transactionIdentifier,
            productId: t.productIdentifier,
          ),
    ],
    adsRemoved:
        info.entitlements.active.containsKey(removeAdsEntitlement) ||
        info.nonSubscriptionTransactions.any(
          (t) => t.productIdentifier == removeAdsProductId,
        ),
  );
}
