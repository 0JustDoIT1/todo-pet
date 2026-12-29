import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/foods.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/pet/domain/taste_rules.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/shop/data/item_service.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import '../../../helpers/feed.dart';

void main() {
  group('테마 먹이 (PRD 3.31)', () {
    test('일반 테마 12개마다 간식급 40P·특별급 120P 하나씩, 효과는 그 등급과 같다', () {
      expect(themeFoods, hasLength(24));
      expect(allFoods.map((f) => f.id).toSet(), hasLength(allFoods.length));
      final themes = {
        for (final t in ItemTheme.values)
          if (t != ItemTheme.basic) t.name,
      };
      for (final theme in themes) {
        final list = themeFoods.where((f) => f.themeId == theme).toList();
        expect(list.map((f) => f.tier), unorderedEquals(['snack', 'special']));
      }
      for (final f in themeFoods) {
        final grade = foodById(f.tier)!;
        expect(f.isTheme, isTrue);
        expect(
          (f.hunger, f.mood, f.affection),
          (grade.hunger, grade.mood, grade.affection),
        );
        expect(f.price, f.tier == 'snack' ? 40 : 120);
        expect(f.nameFor(1), f.nameFor(3)); // 단계와 상관없는 이름
        expect(foodById(f.id), same(f));
      }
      for (final f in foods) {
        expect(f.isTheme, isFalse);
        expect(f.tier, f.id);
      }
    });

    test('좋아하는 먹이 무작위는 등급 먹이에서만 고른다', () {
      final random = Random(3);
      for (var i = 0; i < 50; i++) {
        expect([
          'basic',
          'snack',
          'special',
        ], contains(TasteRules.pickFood(random)));
      }
    });

    test('일기의 가장 좋은 먹이는 등급 순서', () {
      expect(tierRank(foodById('food_parfait')!), 2);
      expect(tierRank(foodById('food_waffle')!), 1);
      expect(tierRank(foodById('basic')!), 0);
    });
  });

  group('PetService 테마 먹이', () {
    late AppDatabase db;
    late DateTime now;
    late PetService pets;
    late ItemService items;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      now = DateTime(2026, 12, 3, 9);
      final points = PointService(db, () => now);
      pets = PetService(db, points, () => now);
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

    Future<int> petWith({required String favorite}) async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
        PetsCompanion(
          favoriteFoodId: Value(favorite),
          favoriteFoodKnown: const Value(false),
          // 먹이마다 배가 꽉 차지 않게 낮춘다
          hunger: const Value(10),
          mood: const Value(10),
        ),
      );
      return id;
    }

    test('사면 먹이 id로 보관하고 그 가격만큼 쓴다', () async {
      await petWith(favorite: 'basic');
      expect(await pets.buyFood('food_waffle'), 1);
      expect((await pets.foodStock())['food_waffle'], 1);
      final spent = await (db.select(
        db.pointHistory,
      )..where((h) => h.itemId.equals('food_waffle'))).getSingle();
      expect(spent.amount, -40);
    });

    test('다른 방에서는 그 등급 효과, 그 테마 방에서는 기분 +5', () async {
      await petWith(favorite: 'basic');
      final plain = await pets.buyThenFeed('food_waffle');
      expect(plain.themeRoom, isFalse);
      final moodPlain = plain.view.mood;

      await db
          .into(db.ownedItems)
          .insert(
            OwnedItemsCompanion.insert(
              itemId: 'bg_cafe',
              kind: ItemKind.background,
              acquiredAt: now,
            ),
          );
      await items.equipBackground('bg_cafe');
      final themed = await pets.buyThenFeed('food_waffle');
      expect(themed.themeRoom, isTrue);
      expect(themed.view.mood, moodPlain + 15 + themeRoomMoodBonus);

      // 다른 테마 먹이는 카페 방이라도 보너스 없음
      final other = await pets.buyThenFeed('food_yakgwa');
      expect(other.themeRoom, isFalse);
    });

    test('좋아하는 먹이 등급이면 테마 먹이도 좋아하고, 발견 기록은 등급으로', () async {
      final id = await petWith(favorite: 'snack');
      final result = await pets.buyThenFeed('food_jelly');
      expect(result.favorite, isTrue);
      expect(result.discoveredFavorite, isTrue);
      expect(result.view.affection, 7); // 5 × 1.5 내림
      final found =
          await (db.select(db.petEvents)..where(
                (e) =>
                    e.petId.equals(id) &
                    e.kind.equalsValue(PetEventKind.foundFood),
              ))
              .getSingle();
      expect(found.value, 'snack');
    });
  });
}
