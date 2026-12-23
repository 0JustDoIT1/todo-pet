import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/error/app_exception.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/rewards/data/reward_service.dart';
import 'package:todo_pet/features/rewards/domain/footprint_reason.dart';
import 'package:todo_pet/features/shop/data/item_service.dart';
import 'package:todo_pet/features/shop/domain/pet_wear.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

import '../../../helpers/no_taste.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late PointService points;
  late PetService pets;
  late ItemService items;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 17, 9);
    points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
    items = ItemService(db, points, pets, () => now);
  });
  tearDown(() => db.close());

  Future<void> givePoints(int amount) => db
      .into(db.pointHistory)
      .insert(
        PointHistoryCompanion.insert(
          amount: amount,
          reason: PointReason.completion,
          date: '2026-12-17',
          createdAt: now,
        ),
      );

  var key = 0;
  Future<void> giveFootprints(int amount) => db
      .into(db.footprintHistory)
      .insert(
        FootprintHistoryCompanion.insert(
          amount: amount,
          reason: FootprintReason.mission,
          refKey: 'test:${key++}',
          date: '2026-12-17',
          createdAt: now,
        ),
      );

  test('액세서리를 포인트로 사면 보유 목록에 액세서리로 들어간다, 한 번만', () async {
    await givePoints(400);
    await items.buyAccessory('acc_red_scarf');
    expect(await points.balance(), 200);
    final owned = (await items.owned()).single;
    expect(owned.itemId, 'acc_red_scarf');
    expect(owned.kind, ItemKind.accessory);
    expect(
      () => items.buyAccessory('acc_red_scarf'),
      throwsA(isA<ItemAlreadyOwned>()),
    );
  });

  test('교환소 한정 액세서리는 포인트로 살 수 없다', () async {
    await givePoints(1000);
    expect(
      () => items.buyAccessory('acc_acorn_cap'),
      throwsA(isA<ItemNotFound>()),
    );
    expect(await points.balance(), 1000);
  });

  test('교환소: 발자국을 쓰고 카드 테두리를 받는다, 같은 것은 한 번만', () async {
    await giveFootprints(30);
    await items.exchange('frame_starlight');
    expect(await RewardService(db, () => now).balance(), 15);
    final owned = (await items.owned()).single;
    expect(owned.kind, ItemKind.frame);
    final spent =
        await (db.select(db.footprintHistory)
              ..where((f) => f.reason.equalsValue(FootprintReason.exchange)))
            .getSingle();
    expect(spent.amount, -15);
    expect(spent.refKey, 'exchange:frame_starlight');
    expect(
      () => items.exchange('frame_starlight'),
      throwsA(isA<ItemAlreadyOwned>()),
    );
  });

  test('교환소: 발자국이 모자라면 바꾸지 못하고 아무것도 남지 않는다', () async {
    await giveFootprints(9);
    expect(
      () => items.exchange('frame_ribbon'),
      throwsA(isA<InsufficientFootprints>()),
    );
    expect(await items.owned(), isEmpty);
    expect(await RewardService(db, () => now).balance(), 9);
  });

  test('교환소: 발자국 한정 액세서리는 액세서리로, 교환소에 없는 것은 못 바꾼다', () async {
    await giveFootprints(30);
    await items.exchange('acc_acorn_cap');
    expect((await items.owned()).single.kind, ItemKind.accessory);
    expect(() => items.exchange('acc_red_scarf'), throwsA(isA<ItemNotFound>()));
  });

  test('산 액세서리·테두리를 펫마다 입히고 벗긴다, 안 산 것은 못 입힌다', () async {
    final catId = await pets.create(speciesId: 'cat', name: '냥이');
    final dogId = await pets.create(speciesId: 'dog', name: '멍이');
    expect(
      () => items.wearAccessory(catId, 'acc_bow_tie'),
      throwsA(isA<ItemNotOwned>()),
    );
    await givePoints(200);
    await items.buyAccessory('acc_bow_tie');
    await giveFootprints(10);
    await items.exchange('frame_ribbon');

    await items.wearAccessory(catId, 'acc_bow_tie');
    await items.wearAccessory(dogId, 'acc_bow_tie');
    await items.setCardFrame(catId, 'frame_ribbon');
    Future<Pet> read(int id) =>
        (db.select(db.pets)..where((p) => p.id.equals(id))).getSingle();
    expect((await read(catId)).accessoryId, 'acc_bow_tie');
    expect((await read(dogId)).accessoryId, 'acc_bow_tie');
    expect((await read(catId)).cardFrameId, 'frame_ribbon');
    expect((await read(dogId)).cardFrameId, equals(null));

    // 액세서리를 테두리 칸에, 테두리를 액세서리 칸에 쓸 수 없다
    expect(
      () => items.setCardFrame(catId, 'acc_bow_tie'),
      throwsA(isA<ItemNotOwned>()),
    );
    expect(
      () => items.wearAccessory(catId, 'frame_ribbon'),
      throwsA(isA<ItemNotOwned>()),
    );

    await items.wearAccessory(catId, null);
    await items.setCardFrame(catId, null);
    expect((await read(catId)).accessoryId, equals(null));
    expect((await read(catId)).cardFrameId, equals(null));
  });

  group('계절·기념일 한정 (PRD 3.28)', () {
    test('계절 소품은 기간이 아니어도 산다 (2026-12-23 한정 → 일반 테마)', () async {
      await givePoints(1000);
      now = DateTime(2027, 7, 1); // 여름
      await items.buy('prop_tulips'); // 봄 소품
      await items.buy('prop_bingsu');
      expect((await items.owned()).map((i) => i.itemId).toSet(), {
        'prop_tulips',
        'prop_bingsu',
      });
    });

    test('한정 액세서리도 그 기간에만, 산 것은 기간이 지나도 입힌다', () async {
      final petId = await pets.create(speciesId: 'cat', name: '냥이');
      await givePoints(1000);
      now = DateTime(2027, 12, 10); // 크리스마스·겨울
      expect(
        () => items.buyAccessory('acc_sakura_pin'),
        throwsA(isA<ItemNotOnSale>()),
      );
      await items.buyAccessory('acc_santa_hat');
      now = DateTime(2028, 4, 1);
      await items.wearAccessory(petId, 'acc_santa_hat');
      final pet = await (db.select(db.pets)).getSingle();
      expect(pet.accessoryId, 'acc_santa_hat');
    });

    test('교환소 소품은 포인트로 못 사고 발자국으로 바꾸면 소품으로 들어온다', () async {
      await givePoints(1000);
      await giveFootprints(30);
      expect(() => items.buy('prop_paw_rug'), throwsA(isA<ItemNotFound>()));
      await items.exchange('prop_paw_rug');
      final owned = (await items.owned()).single;
      expect(owned.kind, ItemKind.prop);
      expect(await RewardService(db, () => now).balance(), 5);
    });
  });

  group('목록', () {
    test('액세서리 12개: 포인트 8개, 발자국 4개, id가 겹치지 않는다', () {
      expect(petAccessories, hasLength(12));
      expect(petAccessories.where((a) => a.price != null), hasLength(8));
      expect(petAccessories.where((a) => a.footprints != null), hasLength(4));
      expect(petAccessories.map((a) => a.id).toSet(), hasLength(12));
    });

    test('교환소: 그림이 있는 발자국 한정 액세서리 + 카드 테두리 6개', () {
      expect(exchangeItems(artReady: const {}), hasLength(6));
      final all = exchangeItems(
        artReady: {for (final a in petAccessories) a.id},
      );
      expect(all, hasLength(10));
      expect(
        all.every((e) => e.footprints >= 10 && e.footprints <= 25),
        isTrue,
      );
      expect(all.map((e) => e.id).toSet(), hasLength(10));
    });
  });
}
