import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/diary_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/pet/domain/taste_rules.dart';
import 'package:todo_pet/features/points/data/point_service.dart';

import '../../../helpers/no_taste.dart';

/// 좋아하는 할 일 (Phase 4, F28, PRD 3.12).
void main() {
  late AppDatabase db;
  late DateTime now;
  late PetService pets;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 14, 10);
    final points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste, null, () => 'health');
  });
  tearDown(() => db.close());

  test('후보는 기타를 뺀 7개이고, 무작위로 고른 값은 늘 그 안', () {
    expect(TasteRules.favoriteCategoryIds, hasLength(7));
    expect(TasteRules.favoriteCategoryIds, isNot(contains('etc')));
    final r = Random(1);
    for (var i = 0; i < 50; i++) {
      expect(
        TasteRules.favoriteCategoryIds,
        contains(TasteRules.pickCategory(r)),
      );
    }
  });

  test('입양할 때 정하고, 처음엔 모른다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    final pet = await (db.select(
      db.pets,
    )..where((p) => p.id.equals(id))).getSingle();
    expect(pet.favoriteCategoryId, 'health');
    expect(pet.favoriteCategoryKnown, isFalse);
  });

  test('좋아하는 카테고리가 아니면 반응 없음', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    expect(await pets.favoriteCategoryDone(['work', null]), isNull);
  });

  test('처음 끝내면 알게 되고 이벤트·일기, 다음부터는 기뻐하기만', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    final first = await pets.favoriteCategoryDone(['work', 'health']);
    expect(first, (petName: '나비', categoryId: 'health', discovered: true));
    final again = await pets.favoriteCategoryDone(['health']);
    expect(again?.discovered, isFalse);

    final events = await db.select(db.petEvents).get();
    expect(
      events
          .where((e) => e.kind == PetEventKind.foundCategory)
          .map((e) => e.value),
      ['health'],
    );
    final today = (await DiaryService(db, () => now).forPet(id)).first;
    expect(today.lines.join(), contains('운동/건강'));
  });

  test('함께하는 펫이 없으면 null', () async {
    expect(await pets.favoriteCategoryDone(['health']), isNull);
  });

  test('v15 전에 입양한 펫(비어 있음)은 처음 읽을 때 정한다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(favoriteCategoryId: Value(null)),
    );
    await pets.activePet();
    final pet = await (db.select(
      db.pets,
    )..where((p) => p.id.equals(id))).getSingle();
    expect(pet.favoriteCategoryId, 'health');
  });
}
