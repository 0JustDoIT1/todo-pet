import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/date/date_key.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/dex_service.dart';
import 'package:todo_pet/features/pet/data/diary_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/behavior_rules.dart';
import 'package:todo_pet/features/pet/domain/life_time_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/rewards/data/reward_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

/// 생활 리듬 맞추기·도감 (PRD 3.26, Phase 5-3).
void main() {
  late AppDatabase db;
  late PointService points;
  late PetService pets;
  late TodoService todos;
  late DexService dex;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 14, 8); // 월요일 아침
    points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
    todos = TodoService(db, points, () => now, pets);
    dex = DexService(db, () => now);
  });
  tearDown(() => db.close());

  Future<void> completeAt(int hour, int n, {int day = 14}) async {
    for (var i = 0; i < n; i++) {
      now = DateTime(2026, 12, day, hour, i);
      final id = await todos.add(
        TodoDraft(type: TodoType.oneTime, title: '할 일', date: dateKey(now)),
      );
      await todos.complete(id);
    }
  }

  test('아침에 많이 끝내면 냥이가 아침형이 되고, 그 주에는 다시 안 바뀐다', () async {
    await pets.create(speciesId: 'cat', name: '냥이');
    await completeAt(8, 5, day: 10); // 지난 주 목요일
    // 이번 주(월요일 14일부터) 끝낸 것은 다음 주에 센다
    await completeAt(21, 6, day: 14);
    now = DateTime(2026, 12, 16, 12); // 수요일에 열어도 월요일 기준

    final changed = await pets.adaptRhythm();
    expect(changed?.petName, '냥이');
    expect(changed?.lifeTime, LifeTime.morning);
    final pet = (await pets.activePet())!.pet;
    expect(pet.lifeTime, 'morning');
    expect(pet.lifeTimeChangedOn, '2026-12-16');
    final events = await (db.select(
      db.petEvents,
    )..where((e) => e.kind.equalsValue(PetEventKind.lifeTimeChanged))).get();
    expect(events.single.value, 'morning');

    // 같은 주에는 다시 안 바뀐다
    expect(await pets.adaptRhythm(), isNull);

    // 일기: 바뀐 날 한 줄, 다음 날 아침에 3개 끝내면 시간대 한 줄
    await completeAt(9, 3, day: 17);
    final diary = await DiaryService(db, () => now).forPet(pet.id);
    expect(diary.first.date, '2026-12-17');
    expect(diary.first.lines, contains('오늘 아침에 같이 할 일을 많이 했어!'));
    expect(diary[1].lines, contains('요즘 같이 지내다 보니 나도 아침형이 됐어!'));
  });

  test('밤에 4개만 끝내면 그대로', () async {
    await pets.create(speciesId: 'dog', name: '멍이');
    await completeAt(21, 4, day: 10);
    now = DateTime(2026, 12, 14, 9);
    expect(await pets.adaptRhythm(), isNull);
  });

  test('본 모션은 한 번만, 그 계열 모션만 도감에 남는다', () async {
    await pets.create(speciesId: 'cat', name: '냥이');
    expect(await dex.recordMove('cat', PetMove.groom), isTrue);
    expect(await dex.recordMove('cat', PetMove.groom), isFalse);
    expect(await dex.recordMove('cat', PetMove.peck), isFalse);

    final cat = (await dex.pages()).firstWhere((p) => p.speciesId == 'cat');
    expect(cat.adopted, isTrue);
    expect(cat.stages, 1);
    expect(cat.seenMoves, {PetMove.groom});
    final dog = (await dex.pages()).firstWhere((p) => p.speciesId == 'dog');
    expect(dog.adopted, isFalse);
    expect(dog.filled, 0);
  });

  test('도감 50%를 채우면 업적 dex_50과 발자국 3', () async {
    await pets.create(speciesId: 'cat', name: '냥이');
    final rewards = RewardService(db, () => now);
    var result = await rewards.sync();
    expect(result.achievements.map((a) => a.id), isNot(contains('dex_50')));

    // 모든 계열 칸을 절반 넘게 채운 것처럼 만든다: 모션을 다 보고 펫을 모두 단짝으로
    for (final id in ['dog', 'rabbit', 'hamster', 'penguin']) {
      await pets.create(speciesId: id, name: id);
    }
    await db.update(db.pets).write(const PetsCompanion(exp: Value(2500)));
    final pages = await dex.pages();
    for (final p in pages) {
      for (final m in p.moves) {
        await dex.recordMove(p.speciesId, m);
      }
    }
    expect(await dex.percent(), greaterThanOrEqualTo(50));
    result = await rewards.sync();
    final dex50 = result.achievements.where((a) => a.id == 'dex_50');
    expect(dex50.single.footprints, 3);
  });
}
