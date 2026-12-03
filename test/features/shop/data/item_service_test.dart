import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/error/app_exception.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/shop/data/item_service.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import 'package:todo_pet/features/todo/data/day_rollover_service.dart';
import 'package:todo_pet/features/todo/data/habit_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late PointService points;
  late ItemService items;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 25, 9);
    points = PointService(db, () => now);
    items = ItemService(
      db,
      points,
      PetService(db, points, () => now, noTaste),
      () => now,
    );
  });
  tearDown(() => db.close());

  /// 테스트용 포인트 지급(완료 지급과 같은 사유로 이력에 남긴다).
  Future<void> give(int amount) => db
      .into(db.pointHistory)
      .insert(
        PointHistoryCompanion.insert(
          amount: amount,
          reason: PointReason.completion,
          date: '2026-11-25',
          createdAt: now,
        ),
      );

  test('배경을 사면 포인트가 빠지고 보유 목록에 들어간다', () async {
    await give(300);
    await items.buy('bg_mint');
    expect(await points.balance(), 100);
    final owned = await items.owned();
    expect(owned.single.itemId, 'bg_mint');
    expect(owned.single.kind, ItemKind.background);
  });

  test('같은 아이템은 한 번만 산다, 포인트가 모자라면 못 산다', () async {
    await give(100);
    await items.buy('prop_cushion');
    await expectLater(
      items.buy('prop_cushion'),
      throwsA(isA<ItemAlreadyOwned>()),
    );
    await expectLater(
      items.buy('bg_night'),
      throwsA(isA<InsufficientPoints>()),
    );
    expect(await points.balance(), 40);
    expect((await items.owned()).length, 1);
  });

  test('배경 장착·해제, 가지지 않은 배경은 장착할 수 없다', () async {
    await give(300);
    expect(await items.equippedBackground(), defaultBackgroundId);
    await expectLater(
      items.equipBackground('bg_mint'),
      throwsA(isA<ItemNotOwned>()),
    );
    await items.buy('bg_mint');
    await items.equipBackground('bg_mint');
    expect(await items.equippedBackground(), 'bg_mint');
    await items.equipBackground(null);
    expect(await items.equippedBackground(), defaultBackgroundId);
  });

  test('소품을 놓고 옮기고 치운다, 위치는 0~1 비율', () async {
    await give(100);
    await items.buy('prop_plant');
    await items.placeProp('prop_plant', 0.2, 1.5);
    var plant = (await items.owned()).single;
    expect((plant.placedX, plant.placedY), (0.2, 1.0));
    await items.removeProp('prop_plant');
    plant = (await items.owned()).single;
    expect(plant.placedX, isNull);
  });

  test('프리즈는 최대 2개까지 산다', () async {
    await give(200);
    await items.buyFreeze();
    await items.buyFreeze();
    expect(await items.freezeCount(), 2);
    await expectLater(items.buyFreeze(), throwsA(isA<FreezeFull>()));
    expect(await points.balance(), 100);
  });

  test('반복 할일을 하나도 안 한 날은 프리즈를 써서 출석 스트릭을 지킨다', () async {
    final todos = TodoService(db, points, () => now);
    final habits = HabitService(db, () => now);
    Future<void> nextDay() async {
      now = now.add(const Duration(days: 1));
      await DayRolloverService(db, () => now).run();
    }

    await give(50);
    await items.buyFreeze();
    final id = await todos.add(
      const TodoDraft(
        type: TodoType.repeat,
        title: '물 마시기',
        repeatWeekdays: TodoRules.everyDay,
      ),
    );
    await todos.complete(id); // 25일 완료
    await nextDay();
    await nextDay(); // 26일 안 함 → 프리즈 사용
    await todos.complete(id); // 27일 완료

    expect(await items.freezeCount(), 0);
    expect(await habits.attendanceStreak(), 3);
    // 습관 스트릭은 프리즈로 지켜지지 않는다 (PRD 3.6).
    expect((await habits.habits()).single.streak, 1);
  });
}
