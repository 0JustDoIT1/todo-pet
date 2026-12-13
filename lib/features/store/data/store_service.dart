import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../points/domain/point_reason.dart';
import '../domain/store_products.dart';
import 'store_client.dart';

/// 결제한 포인트 지급과 광고 제거 (PRD 3.20).
/// 스토어 상태를 받아 아직 지급하지 않은 결제만 포인트로 넣는다(결제 번호로 한 번만).
/// 결제 직후뿐 아니라 앱을 켤 때·구매 복원 때도 같은 방식으로 맞추므로, 결제 뒤 앱이
/// 꺼져도 다음에 켤 때 받는다.
class StoreService {
  StoreService(this._db, this._client, this._now);

  final AppDatabase _db;
  final StoreClient _client;
  final DateTime Function() _now;

  Stream<bool> watchAdsRemoved() => _db
      .select(_db.userProfile)
      .watchSingleOrNull()
      .map((p) => p?.adsRemoved ?? false);

  Future<bool> adsRemoved() async =>
      (await _db.select(_db.userProfile).getSingleOrNull())?.adsRemoved ??
      false;

  /// [snapshot]에서 아직 지급하지 않은 포인트 묶음 결제를 지급하고, 광고 제거를 반영한다.
  /// 이번에 지급한 포인트 합을 돌려준다.
  Future<int> apply(StoreSnapshot snapshot) => _db.transaction(() async {
    var granted = 0;
    for (final p in snapshot.purchases) {
      final pack = pointPackById(p.productId);
      if (pack == null) continue;
      final done = await (_db.select(
        _db.pointHistory,
      )..where((h) => h.purchaseId.equals(p.id))).getSingleOrNull();
      if (done != null) continue;
      await _db
          .into(_db.pointHistory)
          .insert(
            PointHistoryCompanion.insert(
              amount: pack.points,
              reason: PointReason.purchase,
              date: dateKey(_now()),
              itemId: Value(pack.id),
              createdAt: _now(),
              purchaseId: Value(p.id),
            ),
          );
      granted += pack.points;
    }
    if (snapshot.adsRemoved) {
      await _db
          .update(_db.userProfile)
          .write(const UserProfileCompanion(adsRemoved: Value(true)));
    }
    return granted;
  });

  Future<bool> get available => _client.available;

  Future<Map<String, String>> prices() => _client.prices();

  /// 산다. 결제되면 포인트·광고 제거를 반영한 결과를 돌려준다.
  Future<BuyResult> buy(String productId) async {
    final result = await _client.buy(productId);
    if (result is BuyDone) await apply(result.snapshot);
    return result;
  }

  /// 앱을 켤 때: 못 받은 포인트가 있으면 채운다. 스토어에 연결하지 못하면 0.
  Future<int> syncOnStart() async {
    final snapshot = await _client.snapshot();
    return snapshot == null ? 0 : apply(snapshot);
  }

  /// 구매 복원. 스토어에 연결하지 못하면 null, 아니면 광고 제거가 됐는지.
  Future<bool?> restore() async {
    final snapshot = await _client.restore();
    if (snapshot == null) return null;
    await apply(snapshot);
    return snapshot.adsRemoved;
  }
}

final storeClientProvider = Provider<StoreClient>(
  (ref) => RevenueCatStoreClient(),
);

final storeServiceProvider = Provider(
  (ref) => StoreService(
    ref.watch(appDatabaseProvider),
    ref.watch(storeClientProvider),
    ref.watch(nowProvider),
  ),
);

/// 광고 제거를 샀는지.
final adsRemovedProvider = StreamProvider<bool>(
  (ref) => ref.watch(storeServiceProvider).watchAdsRemoved(),
);
