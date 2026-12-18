import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import 'package:todo_pet/features/todo/data/day_rollover_service.dart';

/// 프리즈 판매 중단 (2026-12-18): 쓰지 않고 남은 프리즈는 한 번만 포인트로 돌려준다.
void main() {
  late AppDatabase db;
  late PointService points;
  late DayRolloverService rollover;
  final now = DateTime(2026, 12, 18, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    points = PointService(db, () => now);
    rollover = DayRolloverService(db, () => now);
  });
  tearDown(() => db.close());

  Future<void> boughtFreezes(int count) async {
    for (var i = 0; i < count; i++) {
      await db
          .into(db.pointHistory)
          .insert(
            PointHistoryCompanion.insert(
              amount: -FreezeRules.price,
              reason: PointReason.item,
              date: '2026-12-01',
              itemId: const Value(FreezeRules.itemId),
              createdAt: now,
            ),
          );
    }
  }

  Future<List<PointHistoryData>> refunds() => (db.select(
    db.pointHistory,
  )..where((p) => p.reason.equalsValue(PointReason.refund))).get();

  test('남은 프리즈만 50P씩 한 번 돌려주고, 쓴 날은 그대로 둔다', () async {
    await boughtFreezes(2);
    await db
        .into(db.streakFreezes)
        .insert(StreakFreezesCompanion.insert(date: '2026-12-05', usedAt: now));

    await rollover.run();
    await rollover.run(); // 다시 열어도 또 주지 않는다

    final list = await refunds();
    expect(list, hasLength(1));
    expect(list.single.amount, FreezeRules.price);
    expect(list.single.itemId, FreezeRules.refundId);
    expect(await points.balance(), -2 * FreezeRules.price + FreezeRules.price);
    expect(await db.select(db.streakFreezes).get(), hasLength(1));
  });

  test('프리즈를 산 적이 없거나 다 썼으면 돌려줄 것이 없다', () async {
    await rollover.run();
    expect(await refunds(), isEmpty);

    await boughtFreezes(1);
    await db
        .into(db.streakFreezes)
        .insert(StreakFreezesCompanion.insert(date: '2026-12-05', usedAt: now));
    await rollover.run();
    expect(await refunds(), isEmpty);
  });

  test('프리즈가 남아 있어도 새로 쓰지 않고 돌려준다', () async {
    await boughtFreezes(1);
    await rollover.run();
    expect(await db.select(db.streakFreezes).get(), isEmpty);
    expect(await refunds(), hasLength(1));
  });
}
