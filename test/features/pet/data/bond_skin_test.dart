import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/error/app_exception.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/pet/domain/pet_skins.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/shop/data/item_service.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

import '../../../helpers/no_taste.dart';
import '../../../helpers/feed.dart';

/// 단짝 보상(PRD 3.7)과 펫 색상(PRD 3.8).
void main() {
  late AppDatabase db;
  late DateTime now;
  late PointService points;
  late PetService pets;
  late ItemService items;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 7, 9);
    points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
    items = ItemService(db, points, pets, () => now);
  });
  tearDown(() => db.close());

  Future<void> give(int amount) => db
      .into(db.pointHistory)
      .insert(
        PointHistoryCompanion.insert(
          amount: amount,
          reason: PointReason.completion,
          date: '2026-12-07',
          createdAt: now,
        ),
      );

  Future<void> setPet(int id, PetsCompanion values) =>
      (db.update(db.pets)..where((p) => p.id.equals(id))).write(values);

  Future<List<String?>> bondEvents() async => [
    for (final e in await (db.select(
      db.petEvents,
    )..where((e) => e.kind.equalsValue(PetEventKind.bonded))).get())
      e.value,
  ];

  group('단짝 보상', () {
    test('먹이로 애정도 300에 닿으면 친한 친구 이벤트를 한 번 남긴다', () async {
      await give(100);
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await setPet(
        id,
        const PetsCompanion(
          exp: Value(295),
          stage: Value(3),
          hunger: Value(10),
        ),
      );
      await pets.buyThenFeed('basic'); // 애정도 +5 → 300
      expect(await bondEvents(), ['1']);
      await pets.buyThenFeed('basic'); // 305: 새 단계 아님
      expect(await bondEvents(), ['1']);
    });

    test('탭으로 애정도 500에 닿으면 단짝 이벤트를 남긴다', () async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await setPet(id, const PetsCompanion(exp: Value(499), stage: Value(3)));
      expect(await pets.tap(), isTrue);
      expect(await bondEvents(), ['2']);
    });

    test('친한 친구 뒤에 단짝이 되면 각각 한 번씩 남긴다', () async {
      await give(100);
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await setPet(
        id,
        const PetsCompanion(
          exp: Value(299),
          stage: Value(3),
          hunger: Value(10),
        ),
      );
      await pets.buyThenFeed('basic');
      await setPet(id, const PetsCompanion(exp: Value(498)));
      await pets.buyThenFeed('basic');
      expect(await bondEvents(), ['1', '2']);
    });
  });

  group('색상', () {
    test('함께하는 펫 계열의 색상을 200P에 사고, 한 번만 산다', () async {
      await give(500);
      await pets.create(speciesId: 'cat', name: '나비');
      await items.buySkin('cat_gray');
      expect(await points.balance(), 300);
      final owned = await items.owned();
      expect(owned.single.itemId, 'cat_gray');
      expect(owned.single.kind, ItemKind.skin);
      await expectLater(
        items.buySkin('cat_gray'),
        throwsA(isA<ItemAlreadyOwned>()),
      );
      expect(await points.balance(), 300);
    });

    test('없는 펫 계열의 색상·없는 색상은 살 수 없고 포인트도 그대로다', () async {
      await give(500);
      await pets.create(speciesId: 'cat', name: '나비');
      await expectLater(
        items.buySkin('dog_choco'),
        throwsA(isA<PetNotFound>()),
      );
      await expectLater(
        items.buySkin('cat_pink'),
        throwsA(isA<ItemNotFound>()),
      );
      expect(await points.balance(), 500);
    });

    test('포인트가 모자라면 사지 못한다', () async {
      await give(150);
      await pets.create(speciesId: 'cat', name: '나비');
      await expectLater(
        items.buySkin('cat_black'),
        throwsA(isA<InsufficientPoints>()),
      );
      expect(await items.owned(), isEmpty);
    });

    test('산 색상만 입고, 기본색(null)으로 되돌릴 수 있다', () async {
      await give(500);
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await expectLater(
        pets.wearSkin(id, 'cat_cream'),
        throwsA(isA<ItemNotOwned>()),
      );
      await items.buySkin('cat_cream');
      await pets.wearSkin(id, 'cat_cream');
      expect((await pets.activePet())!.pet.skinId, 'cat_cream');
      await pets.wearSkin(id, null);
      expect((await pets.activePet())!.pet.skinId, isNull);
    });

    test('다른 계열 색상은 입을 수 없다', () async {
      await give(500);
      final cat = await pets.create(speciesId: 'cat', name: '나비');
      await pets.create(speciesId: 'dog', name: '바둑');
      await items.buySkin('dog_white');
      await expectLater(
        pets.wearSkin(cat, 'dog_white'),
        throwsA(isA<ItemNotFound>()),
      );
    });

    test('색상 목록: 시작 계열마다 3색, id는 겹치지 않는다', () {
      for (final sp in ['cat', 'dog', 'rabbit']) {
        expect(skinsFor(sp).length, 3, reason: sp);
      }
      expect(petSkins.map((s) => s.id).toSet().length, petSkins.length);
    });
  });
}
