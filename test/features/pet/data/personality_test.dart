import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/behavior_rules.dart';
import 'package:todo_pet/features/points/data/point_service.dart';

import '../../../helpers/no_taste.dart';

/// 성격 (PRD 3.18): 입양할 때 정하고, 비어 있으면(v13 전 입양) 처음 읽을 때 정한다.
void main() {
  late AppDatabase db;
  late PetService pets;
  final now = DateTime(2026, 12, 9, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste, () => Personality.shy);
  });
  tearDown(() => db.close());

  test('입양하면 성격이 정해진다', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    final pet = (await pets.allPets()).single;
    expect(Personality.byId(pet.personality), Personality.shy);
  });

  test('성격이 비어 있는 펫은 처음 읽을 때 정해 저장한다', () async {
    final id = await pets.create(speciesId: 'dog', name: '콩');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(personality: Value(null)),
    );
    final pet = (await pets.activePet())!.pet;
    expect(pet.personality, 'shy');
    expect((await db.select(db.pets).getSingle()).personality, 'shy');
  });

  test('이미 정해진 성격은 바꾸지 않는다', () async {
    final id = await pets.create(speciesId: 'rabbit', name: '토리');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(personality: Value('active')),
    );
    expect((await pets.activePet())!.pet.personality, 'active');
  });
}
