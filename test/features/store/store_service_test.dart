import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/store/data/store_client.dart';
import 'package:todo_pet/features/store/data/store_service.dart';
import 'package:todo_pet/features/store/domain/store_products.dart';

/// 스토어 대신 정해 둔 결과를 돌려준다.
class FakeStore implements StoreClient {
  bool ok = true;
  BuyResult next = const BuyCancelled();
  StoreSnapshot? state = const StoreSnapshot();

  @override
  Future<bool> get available async => ok;

  @override
  Future<Map<String, String>> prices() async => const {};

  @override
  Future<BuyResult> buy(String productId) async => next;

  @override
  Future<StoreSnapshot?> snapshot() async => state;

  @override
  Future<StoreSnapshot?> restore() async => state;
}

/// 유료 포인트·광고 제거 (Phase 4, PRD 3.20).
void main() {
  late AppDatabase db;
  late FakeStore store;
  late StoreService service;
  late PointService points;
  DateTime now() => DateTime(2026, 12, 14, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = FakeStore();
    service = StoreService(db, store, now);
    points = PointService(db, now);
  });
  tearDown(() => db.close());

  const pack500 = StorePurchase(id: 'GPA.1', productId: 'points_500');

  test('결제하면 묶음 포인트를 구매 사유·결제 번호로 남긴다', () async {
    store.next = const BuyDone(StoreSnapshot(purchases: [pack500]));
    expect(await service.buy('points_500'), isA<BuyDone>());
    expect(await points.balance(), 500);
    final row = await db.select(db.pointHistory).getSingle();
    expect(row.reason, PointReason.purchase);
    expect(row.itemId, 'points_500');
    expect(row.purchaseId, 'GPA.1');
  });

  test('같은 결제 번호는 한 번만 지급한다 (앱을 켤 때·복원 때 다시 와도)', () async {
    store.state = const StoreSnapshot(purchases: [pack500]);
    expect(await service.syncOnStart(), 500);
    expect(await service.syncOnStart(), 0);
    await service.restore();
    expect(await points.balance(), 500);
    // 새 결제는 따로 지급
    store.state = const StoreSnapshot(
      purchases: [
        pack500,
        StorePurchase(id: 'GPA.2', productId: 'points_1500'),
      ],
    );
    expect(await service.syncOnStart(), 1500);
    expect(await points.balance(), 2000);
  });

  test('모르는 상품·광고 제거 결제는 포인트를 주지 않는다', () async {
    store.state = const StoreSnapshot(
      purchases: [
        StorePurchase(id: 'x', productId: 'unknown'),
        StorePurchase(id: 'y', productId: removeAdsProductId),
      ],
      adsRemoved: true,
    );
    expect(await service.syncOnStart(), 0);
    expect(await points.balance(), 0);
    expect(await service.adsRemoved(), isTrue);
  });

  test('취소·실패하면 아무것도 바뀌지 않는다', () async {
    store.next = const BuyCancelled();
    await service.buy('points_500');
    store.next = const BuyFailed();
    await service.buy('points_500');
    expect(await points.balance(), 0);
  });

  test('산 포인트는 하루 상한(완료 지급)에 들어가지 않는다', () async {
    store.state = const StoreSnapshot(purchases: [pack500]);
    await service.syncOnStart();
    expect(await points.todayEarned(), 0);
  });

  test('스토어에 연결하지 못하면 앱을 켤 때 0, 복원은 null', () async {
    store.state = null;
    expect(await service.syncOnStart(), 0);
    expect(await service.restore(), isNull);
  });

  test('복원: 광고 제거를 되살린다', () async {
    expect(await service.adsRemoved(), isFalse);
    store.state = const StoreSnapshot(adsRemoved: true);
    expect(await service.restore(), isTrue);
    expect(await service.adsRemoved(), isTrue);
  });

  test('묶음 4가지, 많이 살수록 1원당 포인트가 많다', () {
    expect(pointPacks.map((p) => p.points), [500, 1500, 3300, 7000]);
    int won(PointPack p) =>
        int.parse(p.defaultPrice.replaceAll(RegExp(r'\D'), ''));
    final perWon = [for (final p in pointPacks) p.points / won(p)];
    for (var i = 1; i < perWon.length; i++) {
      expect(perWon[i], greaterThan(perWon[i - 1]));
    }
  });
}
