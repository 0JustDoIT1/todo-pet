import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/text/josa.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/foods.dart';
import 'package:todo_pet/features/pet/domain/taste_rules.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/shop/data/item_service.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import '../../../helpers/feed.dart';

void main() {
  group('TasteRules (PRD 3.12)', () {
    test('좋아하는 먹이는 기분·애정도 1.5배(내림), 배고픔은 그대로', () {
      final basic = foodById('basic')!;
      final special = foodById('special')!;
      expect(TasteRules.foodEffect(basic, favorite: false), (
        hunger: 20,
        mood: 5,
        affection: 5,
      ));
      expect(TasteRules.foodEffect(basic, favorite: true), (
        hunger: 20,
        mood: 7,
        affection: 7,
      ));
      expect(TasteRules.foodEffect(special, favorite: true), (
        hunger: 50,
        mood: 45,
        affection: 22,
      ));
    });

    test('좋아하는 배경이 장착돼 있으면 기분이 시간당 1만 준다', () {
      expect(
        TasteRules.moodPerHour(
          favoriteBackgroundId: 'bg_mint',
          equippedBackgroundId: 'bg_mint',
        ),
        1.0,
      );
      expect(
        TasteRules.moodPerHour(
          favoriteBackgroundId: 'bg_mint',
          equippedBackgroundId: defaultBackgroundId,
        ),
        2.0,
      );
    });

    test('무작위로 고른 취향은 항상 있는 먹이·배경이다', () {
      final random = Random(1);
      for (var i = 0; i < 50; i++) {
        expect(foodById(TasteRules.pickFood(random)), isNotNull);
        expect(
          allBackgroundIds,
          contains(TasteRules.pickBackground(random, allBackgroundIds)),
        );
      }
    });
  });

  test('조사: 받침 있으면 은, 없으면 는', () {
    expect(Josa.topic('냥이'), '냥이는');
    expect(Josa.topic('콩'), '콩은');
    expect(Josa.topic('Coco'), 'Coco는');
  });

  group('PetService·ItemService 취향', () {
    late AppDatabase db;
    late DateTime now;
    late PointService points;
    late PetService pets;
    late ItemService items;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      now = DateTime(2026, 12, 3, 9);
      points = PointService(db, () => now);
      pets = PetService(db, points, () => now, randomTaste(Random(7)));
      items = ItemService(db, points, pets, () => now);
      await db
          .into(db.pointHistory)
          .insert(
            PointHistoryCompanion.insert(
              amount: 5000,
              reason: PointReason.values.first,
              date: '2026-12-03',
              createdAt: now,
            ),
          );
    });
    tearDown(() => db.close());

    Future<void> setTaste(int id, {String? food, String? background}) =>
        (db.update(db.pets)..where((p) => p.id.equals(id))).write(
          PetsCompanion(
            favoriteFoodId: food == null ? const Value.absent() : Value(food),
            favoriteBackgroundId: background == null
                ? const Value.absent()
                : Value(background),
          ),
        );

    test('입양하면 좋아하는 먹이·배경이 정해지고 아직 모른다', () async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      final pet = (await pets.allPets()).single;
      expect(pet.id, id);
      expect(foodById(pet.favoriteFoodId!), isNotNull);
      expect(allBackgroundIds, contains(pet.favoriteBackgroundId));
      expect(pet.favoriteFoodKnown, isFalse);
    });

    test('취향이 비어 있는 펫(v7 전 입양)은 처음 읽을 때 정한다', () async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
        const PetsCompanion(
          favoriteFoodId: Value(null),
          favoriteBackgroundId: Value(null),
        ),
      );
      final pet = (await pets.activePet())!.pet;
      expect(pet.favoriteFoodId, isNotNull);
      expect(pet.favoriteBackgroundId, isNotNull);
      final saved = await db.select(db.pets).getSingle();
      expect(saved.favoriteFoodId, pet.favoriteFoodId);
    });

    test('좋아하는 먹이: 효과가 크고 처음 한 번만 알게 된다', () async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await setTaste(id, food: 'snack', background: 'bg_night');

      final first = await pets.buyThenFeed('snack');
      expect(first.favorite, isTrue);
      expect(first.discoveredFavorite, isTrue);
      expect(first.view.affection, 7); // 5 × 1.5 내림
      expect(first.view.pet.favoriteFoodKnown, isTrue);

      now = now.add(const Duration(hours: 12));
      final second = await pets.buyThenFeed('snack');
      expect(second.favorite, isTrue);
      expect(second.discoveredFavorite, isFalse);

      now = now.add(const Duration(hours: 12));
      final other = await pets.buyThenFeed('basic');
      expect(other.favorite, isFalse);
      expect(other.view.affection, 7 + 7 + 5);
    });

    test('좋아하는 배경을 장착하면 기분이 덜 줄고, 처음 장착할 때 알게 된다', () async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await setTaste(id, food: 'basic', background: 'bg_mint');
      await db
          .into(db.ownedItems)
          .insert(
            OwnedItemsCompanion.insert(
              itemId: 'bg_mint',
              kind: ItemKind.background,
              acquiredAt: now,
            ),
          );

      // 기본 방에서 10시간: 80 - 20 = 60
      now = now.add(const Duration(hours: 10));
      expect((await pets.activePet())!.mood, 60);

      // 좋아하는 방으로 바꾸면 그 뒤로는 시간당 1: 10시간 뒤 50
      expect(await items.equipBackground('bg_mint'), '나비');
      now = now.add(const Duration(hours: 10));
      expect((await pets.activePet())!.mood, 50);

      // 다시 기본 방으로: 바꾸기 전까지는 좋아하는 방 기준으로 확정, 그 뒤 시간당 2
      expect(await items.equipBackground(null), isNull);
      now = now.add(const Duration(hours: 5));
      expect((await pets.activePet())!.mood, 40);

      // 두 번째 장착에서는 다시 알리지 않는다
      expect(await items.equipBackground('bg_mint'), isNull);
    });

    test('펫을 바꿨는데 새 펫이 지금 방을 좋아하면 알게 된다', () async {
      await pets.create(speciesId: 'cat', name: '나비');
      final dog = await pets.create(speciesId: 'dog', name: '멍이');
      await setTaste(dog, background: defaultBackgroundId);
      await (db.update(db.pets)..where((p) => p.id.equals(dog))).write(
        const PetsCompanion(favoriteBackgroundKnown: Value(false)),
      );
      expect(await pets.setActive(dog), isTrue);
      expect(
        (await pets.allPets())
            .firstWhere((p) => p.id == dog)
            .favoriteBackgroundKnown,
        isTrue,
      );
    });
  });
}
