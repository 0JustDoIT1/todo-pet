import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/feed.dart';
import '../../../helpers/no_taste.dart';

/// 애정도 개편 (PRD 3.3, Phase 5): 할 일 +2(하루 +10), 먹이 하루 +20, 우정 레벨 (3.7).
void main() {
  late AppDatabase db;
  late PointService points;
  late PetService pets;
  late TodoService todos;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 15, 9);
    points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
    todos = TodoService(db, points, () => now, pets);
  });
  tearDown(() => db.close());

  Future<Pet> petRow(int id) =>
      (db.select(db.pets)..where((p) => p.id.equals(id))).getSingle();

  Future<int> addTodo(String title) => todos.add(
    TodoDraft(type: TodoType.oneTime, title: title, date: '2026-12-15'),
  );

  Future<void> givePoints(int amount) => db
      .into(db.pointHistory)
      .insert(
        PointHistoryCompanion.insert(
          amount: amount,
          reason: PointReason.purchase,
          date: '2026-12-15',
          createdAt: now,
        ),
      );

  test('할 일을 끝내면 함께하는 펫 애정도가 2씩, 하루 10까지 오른다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    for (var i = 0; i < 6; i++) {
      await todos.complete(await addTodo('할 일 $i'));
    }
    final pet = await petRow(id);
    expect(pet.exp, 10);
    expect(pet.todoAffectionToday, 10);
    expect(pet.affectionDate, '2026-12-15');
    // 배고픔·기분·갱신 시각은 그대로
    expect(pet.hunger, 80);
  });

  test('완료를 취소해도 오른 애정도는 빼지 않는다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    final todo = await addTodo('산책');
    await todos.complete(todo);
    await todos.cancel(todo);
    expect((await petRow(id)).exp, 2);
  });

  test('다음 날에는 할 일 상한이 다시 0부터다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(
        affectionDate: Value('2026-12-14'),
        todoAffectionToday: Value(10),
        foodAffectionToday: Value(20),
      ),
    );
    expect(await pets.gainFromTodo(), 2);
    final pet = await petRow(id);
    expect(pet.todoAffectionToday, 2);
    expect(pet.foodAffectionToday, 0);
  });

  test('펫이 없으면 할 일을 끝내도 애정도 없이 포인트만 받는다', () async {
    final grant = await todos.complete(await addTodo('청소'));
    expect(grant, greaterThan(0));
    expect(await pets.gainFromTodo(), 0);
  });

  test('먹이로 오르는 애정도는 하루 20까지, 넘으면 배고픔·기분만 오른다', () async {
    await givePoints(1000);
    final id = await pets.create(speciesId: 'cat', name: '나비');
    // 특별 먹이는 애정도 +15
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(hunger: Value(0)),
    );
    await pets.buyThenFeed('special');
    expect((await petRow(id)).exp, 15);
    await pets.buyThenFeed('basic'); // +5 → 20
    expect((await petRow(id)).exp, 20);
    final before = await petRow(id);
    await pets.buyThenFeed('basic'); // 상한
    final after = await petRow(id);
    expect(after.exp, 20);
    expect(after.foodAffectionToday, 20);
    expect(after.hunger, greaterThan(before.hunger));
  });

  test('먹이 상한과 할 일 상한은 따로 센다', () async {
    await givePoints(1000);
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(
        hunger: Value(0),
        affectionDate: Value('2026-12-15'),
        foodAffectionToday: Value(20),
      ),
    );
    expect(await pets.gainFromTodo(), 2);
    expect((await petRow(id)).foodAffectionToday, 20);
  });

  test('우정 레벨이 오를 때마다 펫 이벤트를 남긴다 (PRD 3.7)', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(exp: Value(698), stage: Value(3)),
    );
    await pets.gainFromTodo(); // 700 → Lv 1
    final events = await (db.select(
      db.petEvents,
    )..where((e) => e.kind.equalsValue(PetEventKind.friendLevel))).get();
    expect(events.map((e) => e.value), ['1']);
  });
}
