import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/diary_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';

import '../../../helpers/no_taste.dart';
import '../../../helpers/feed.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late PetService pets;
  late DiaryService diary;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 1, 9);
    final points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
    diary = DiaryService(db, () => now);
    await db
        .into(db.pointHistory)
        .insert(
          PointHistoryCompanion.insert(
            amount: 5000,
            reason: PointReason.completion,
            date: '2026-11-30',
            createdAt: now,
          ),
        );
  });
  tearDown(() => db.close());

  Future<List<PetEventKind>> kinds(int petId) async => [
    for (final e in await (db.select(
      db.petEvents,
    )..where((e) => e.petId.equals(petId))).get())
      e.kind,
  ];

  Future<int> addTodo(TodoType type) => db
      .into(db.todos)
      .insert(
        TodosCompanion.insert(
          type: type,
          title: '비밀 제목',
          difficulty: Difficulty.low,
          startDate: '2026-11-01',
          createdAt: now,
          repeatWeekdays: Value(type == TodoType.repeat ? 127 : null),
        ),
      );

  Future<void> complete(int todoId, String date) => db
      .into(db.todoOccurrences)
      .insert(
        TodoOccurrencesCompanion.insert(
          todoId: todoId,
          date: date,
          status: OccurrenceStatus.completed,
          completedAt: Value(now),
        ),
      );

  group('펫 이벤트 기록 (PRD 3.13)', () {
    test('입양·먹이·성장·좋아하는 먹이 발견을 남긴다', () async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
        const PetsCompanion(exp: Value(48), favoriteFoodId: Value('basic')),
      );
      await pets.buyThenFeed('basic'); // 애정도 48 + 7 → 2단계
      expect(await kinds(id), [
        PetEventKind.adopted,
        PetEventKind.fed,
        PetEventKind.grew,
        PetEventKind.foundFood,
      ]);
      final grew = await (db.select(
        db.petEvents,
      )..where((e) => e.kind.equalsValue(PetEventKind.grew))).getSingle();
      expect(grew.value, '2');
      expect(grew.date, '2026-12-01');
    });

    test('좋아하는 방을 알게 되면 남긴다', () async {
      final id = await pets.create(speciesId: 'cat', name: '나비');
      await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
        const PetsCompanion(favoriteBackgroundId: Value('bg_default')),
      );
      expect(await pets.discoverFavoriteBackground(), '나비');
      expect(await kinds(id), [
        PetEventKind.adopted,
        PetEventKind.foundBackground,
      ]);
    });
  });

  group('DiaryService', () {
    test('함께한 날부터 날짜별로, 그 펫이 먹은 것만, 할일 제목 없이', () async {
      final once = await addTodo(TodoType.oneTime);
      final once2 = await addTodo(TodoType.oneTime);
      await complete(once, '2026-11-30'); // 입양 전: 빠진다

      final cat = await pets.create(speciesId: 'cat', name: '나비');
      final dog = await pets.create(speciesId: 'dog', name: '멍이');
      await pets.buyThenFeed('snack'); // 나비가 먹음 (1단계 메뉴)

      now = DateTime(2026, 12, 2, 9);
      await complete(once2, '2026-12-02');
      await pets.setActive(dog);
      await pets.buyThenFeed('special'); // 멍이가 먹음: 나비 일기에는 없다

      final days = await diary.forPet(cat);
      expect([for (final d in days) d.date], ['2026-12-02', '2026-12-01']);
      expect(days.last.lines, ['오늘부터 함께하게 됐어! 앞으로 잘 부탁해.', '맛있는 과일 퓨레를 먹었어!']);
      expect(days.first.lines, ['오늘 할 일 1개를 같이 끝냈어!']);
      for (final d in days) {
        expect(d.lines.join(), isNot(contains('비밀 제목')));
      }
    });

    test('출석 스트릭 3일째에 기념 문장', () async {
      final habit = await addTodo(TodoType.repeat);
      final cat = await pets.create(speciesId: 'cat', name: '나비');
      for (final d in ['2026-12-01', '2026-12-02', '2026-12-03']) {
        await complete(habit, d);
      }
      now = DateTime(2026, 12, 3, 21);
      final days = await diary.forPet(cat);
      expect(days.first.date, '2026-12-03');
      expect(days.first.lines, contains('벌써 3일 연속으로 함께 해냈어!'));
      expect(days[1].lines.join(), isNot(contains('연속')));
    });

    test('먹이 이름은 그날 단계의 메뉴', () async {
      final cat = await pets.create(speciesId: 'cat', name: '나비');
      await (db.update(db.pets)..where((p) => p.id.equals(cat))).write(
        const PetsCompanion(exp: Value(49)),
      );
      await pets.buyThenFeed('basic'); // 1단계 때 먹고 2단계로
      now = DateTime(2026, 12, 2, 9);
      await pets.buyThenFeed('basic'); // 2단계 메뉴
      final days = await diary.forPet(cat);
      expect(days.first.lines, ['맛있는 기본 사료를 먹었어!']);
      expect(days.last.lines, contains('오늘 2단계로 쑥 자랐어!'));
    });

    test('상점에서 입양한 v8 전 펫은 입양 기록 날짜부터', () async {
      final once = await addTodo(TodoType.oneTime);
      await complete(once, '2026-11-30');
      await pets.create(speciesId: 'cat', name: '나비');
      final dog = await pets.adopt(speciesId: 'dog', name: '멍이');
      // v8 전 펫처럼 이벤트를 지운다
      await db.delete(db.petEvents).go();
      final once2 = await addTodo(TodoType.oneTime);
      await complete(once2, '2026-12-01');
      final days = await diary.forPet(dog);
      expect([for (final d in days) d.date], ['2026-12-01']);
    });
  });
}
