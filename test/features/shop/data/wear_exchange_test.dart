import 'package:drift/drift.dart' hide isNull, isNotNull;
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
import 'package:todo_pet/features/shop/domain/limited_rules.dart';
import 'package:todo_pet/features/shop/domain/pet_flair.dart';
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

  test('걸음 자국을 포인트로 사면 보유 목록에 그 종류로 들어간다, 한 번만', () async {
    await givePoints(400);
    await items.buyFlair('trail_heart');
    expect(await points.balance(), 250);
    final owned = (await items.owned()).single;
    expect(owned.itemId, 'trail_heart');
    expect(owned.kind, ItemKind.trail);
    expect(
      () => items.buyFlair('trail_heart'),
      throwsA(isA<ItemAlreadyOwned>()),
    );
  });

  test('교환소 한정 꾸밈은 포인트로 살 수 없다', () async {
    await givePoints(1000);
    expect(() => items.buyFlair('bubble_cloud'), throwsA(isA<ItemNotFound>()));
    expect(() => items.buyFlair('acc_red_scarf'), throwsA(isA<ItemNotFound>()));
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

  test('교환소: 생각 풍선·반짝임은 그 종류로, 교환소에 없는 것은 못 바꾼다', () async {
    await giveFootprints(60);
    await items.exchange('bubble_cloud');
    await items.exchange('aura_firefly');
    final kinds = {for (final i in await items.owned()) i.itemId: i.kind};
    expect(kinds, {
      'bubble_cloud': ItemKind.bubble,
      'aura_firefly': ItemKind.aura,
    });
    expect(() => items.exchange('trail_heart'), throwsA(isA<ItemNotFound>()));
    expect(() => items.exchange('acc_acorn_cap'), throwsA(isA<ItemNotFound>()));
  });

  test('산 꾸밈·테두리를 펫마다 고르고 뺀다, 안 산 것·다른 자리 것은 못 고른다', () async {
    final catId = await pets.create(speciesId: 'cat', name: '냥이');
    final dogId = await pets.create(speciesId: 'dog', name: '멍이');
    expect(
      () => items.setFlair(catId, FlairSlot.trail, 'trail_heart'),
      throwsA(isA<ItemNotOwned>()),
    );
    await givePoints(400);
    await items.buyFlair('trail_heart');
    await items.buyFlair('aura_sparkle');
    await giveFootprints(10);
    await items.exchange('frame_ribbon');

    await items.setFlair(catId, FlairSlot.trail, 'trail_heart');
    await items.setFlair(dogId, FlairSlot.trail, 'trail_heart');
    await items.setFlair(catId, FlairSlot.aura, 'aura_sparkle');
    await items.setCardFrame(catId, 'frame_ribbon');
    Future<Pet> read(int id) =>
        (db.select(db.pets)..where((p) => p.id.equals(id))).getSingle();
    expect((await read(catId)).trailId, 'trail_heart');
    expect((await read(dogId)).trailId, 'trail_heart');
    expect((await read(catId)).auraId, 'aura_sparkle');
    expect((await read(dogId)).auraId, equals(null));
    expect((await read(catId)).cardFrameId, 'frame_ribbon');

    // 걸음 자국을 반짝임 자리에, 테두리를 꾸밈 자리에 쓸 수 없다
    expect(
      () => items.setFlair(catId, FlairSlot.aura, 'trail_heart'),
      throwsA(isA<ItemNotOwned>()),
    );
    expect(
      () => items.setFlair(catId, FlairSlot.bubble, 'frame_ribbon'),
      throwsA(isA<ItemNotOwned>()),
    );
    expect(
      () => items.setCardFrame(catId, 'trail_heart'),
      throwsA(isA<ItemNotOwned>()),
    );

    await items.setFlair(catId, FlairSlot.trail, null);
    await items.setCardFrame(catId, null);
    expect((await read(catId)).trailId, equals(null));
    expect((await read(catId)).cardFrameId, equals(null));
  });

  test('전용 자리는 가진 쉬기 소품만 고른다', () async {
    final catId = await pets.create(speciesId: 'cat', name: '냥이');
    await givePoints(500);
    expect(
      () => items.setBed(catId, 'prop_cushion'),
      throwsA(isA<ItemNotOwned>()),
    );
    await items.buy('prop_cushion');
    await items.buy('prop_ball'); // 콩콩 뛰는 소품이라 자리가 될 수 없다
    expect(
      () => items.setBed(catId, 'prop_ball'),
      throwsA(isA<ItemNotOwned>()),
    );
    await items.setBed(catId, 'prop_cushion');
    final pet = await (db.select(db.pets)).getSingle();
    expect(pet.bedPropId, 'prop_cushion');
    await items.setBed(catId, null);
    expect((await (db.select(db.pets)).getSingle()).bedPropId, equals(null));
  });

  test('뺀 액세서리: 포인트로 산 것은 포인트, 바꾼 것은 발자국으로 한 번만 돌려준다', () async {
    final catId = await pets.create(speciesId: 'cat', name: '냥이');
    // 예전 기기 데이터: 포인트로 산 빨간 목도리(200P), 발자국 10으로 바꾼 도토리 모자
    for (final id in ['acc_red_scarf', 'acc_acorn_cap']) {
      await db
          .into(db.ownedItems)
          .insert(
            OwnedItemsCompanion.insert(
              itemId: id,
              kind: ItemKind.accessory,
              acquiredAt: now,
            ),
          );
    }
    await db
        .into(db.footprintHistory)
        .insert(
          FootprintHistoryCompanion.insert(
            amount: -10,
            reason: FootprintReason.exchange,
            refKey: 'exchange:acc_acorn_cap',
            date: '2026-12-17',
            createdAt: now,
          ),
        );
    await (db.update(db.pets)..where((p) => p.id.equals(catId))).write(
      const PetsCompanion(accessoryId: Value('acc_acorn_cap')),
    );
    final before = await points.balance();

    final got = await items.refundAccessories();
    expect(got, (points: 200, footprints: 10));
    expect(await points.balance(), before + 200);
    expect(await RewardService(db, () => now).balance(), 0);
    expect(await items.owned(), isEmpty);
    expect((await (db.select(db.pets)).getSingle()).accessoryId, equals(null));

    // 두 번째는 아무것도 하지 않는다
    expect(await items.refundAccessories(), (points: 0, footprints: 0));
    expect(await points.balance(), before + 200);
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

    test('계절 걸음 자국도 기간이 아니어도 산다', () async {
      await givePoints(1000);
      now = DateTime(2027, 7, 1); // 여름
      await items.buyFlair('trail_snow'); // 겨울
      expect((await items.owned()).single.kind, ItemKind.trail);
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
    test('꾸밈: 포인트·발자국 중 하나만, id가 겹치지 않고 자리에 맞는 그림 정보가 있다', () {
      expect(petFlairs.map((f) => f.id).toSet(), hasLength(petFlairs.length));
      for (final f in petFlairs) {
        expect(
          (f.price == null) != (f.footprints == null),
          isTrue,
          reason: f.id,
        );
        if (f.slot == FlairSlot.bubble) {
          expect(f.bubbleStyle, isNotNull, reason: f.id);
          expect(f.footprints, isNotNull, reason: f.id);
        } else {
          expect(f.particle, isNotNull, reason: f.id);
        }
      }
      // 계절 걸음 자국은 기간마다 하나
      for (final p in LimitedPeriod.values) {
        expect(
          petFlairs.where((f) => f.season == p && f.slot == FlairSlot.trail),
          hasLength(1),
          reason: p.name,
        );
      }
    });

    test('교환소: 카드 테두리 6개 + 꾸밈, 발자국 10~30', () {
      expect(exchangeItems(), hasLength(6));
      final all = [
        ...exchangeItems(),
        for (final f in exchangeFlairs)
          (id: f.id, name: f.name, footprints: f.footprints!),
      ];
      expect(
        all.every((e) => e.footprints >= 10 && e.footprints <= 30),
        isTrue,
      );
      expect(all.map((e) => e.id).toSet(), hasLength(all.length));
    });
  });
}
