import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/diary_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/diary_rules.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/points/data/point_service.dart';

import '../../../helpers/no_taste.dart';

/// 테마 방에서 지낸 날 (PRD 3.33): 펫·날짜마다 한 번 남기고 일기에 한 줄.
void main() {
  late AppDatabase db;
  late DateTime now;
  late PetService pets;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 24, 10);
    pets = PetService(db, PointService(db, () => now), () => now, noTaste);
  });
  tearDown(() => db.close());

  Future<List<PetEvent>> roomEvents() async => [
    for (final e in await db.select(db.petEvents).get())
      if (e.kind == PetEventKind.roomTheme) e,
  ];

  test('테마 배경이면 하루 한 번만, 기본·일반 배경이면 남기지 않는다', () async {
    await pets.noteRoomTheme('bg_cafe'); // 펫이 없으면 아무것도 안 함
    expect(await roomEvents(), isEmpty);

    final id = await pets.create(speciesId: 'cat', name: '나비');
    await pets.noteRoomTheme('bg_default');
    await pets.noteRoomTheme('bg_mint');
    expect(await roomEvents(), isEmpty);

    await pets.noteRoomTheme('bg_cafe');
    await pets.noteRoomTheme('bg_camp'); // 같은 날 두 번째는 남기지 않는다
    final events = await roomEvents();
    expect(events.single.value, 'cafe');
    expect(events.single.petId, id);

    now = DateTime(2026, 12, 25, 9);
    await pets.noteRoomTheme('bg_camp');
    expect((await roomEvents()).map((e) => e.value), ['cafe', 'camping']);

    final diary = await DiaryService(db, () => now).forPet(id);
    final christmas = diary.firstWhere((d) => d.date == '2026-12-25');
    expect(christmas.entries.map((e) => e.kind), contains(DiaryKind.room));
    expect(christmas.lines, contains(DiaryRules.roomLines['camping']));
  });

  test('일기 문장 순서: 스트릭 뒤, 완료 앞, 3문장 상한 안', () {
    final lines = DiaryRules.entries(
      const DiaryDayInput(
        date: '2026-12-24',
        attendanceStreak: 7,
        roomThemeId: 'hanok',
        completed: 2,
        bestFoodName: '젖병',
      ),
    );
    expect(lines.map((e) => e.kind), [
      DiaryKind.streak,
      DiaryKind.room,
      DiaryKind.completed,
    ]);
    // 모르는 테마는 쓰지 않는다
    expect(
      DiaryRules.lines(
        const DiaryDayInput(date: '2026-12-24', roomThemeId: 'basic'),
      ),
      isEmpty,
    );
  });
}
