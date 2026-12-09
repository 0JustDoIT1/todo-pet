import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/diary_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/points/data/point_service.dart';

import '../../../helpers/no_taste.dart';

/// 축하 모션은 하루 한 번 (PRD 3.18). 앱을 다시 켜도 같은 날 또 보내지 않게
/// 펫 이벤트로 남긴다.
void main() {
  late AppDatabase db;
  late DateTime now;
  late PetService pets;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 9, 20);
    final points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
  });
  tearDown(() => db.close());

  test('함께하는 펫이 없으면 축하하지 않는다', () async {
    expect(await pets.celebrateToday(), isFalse);
  });

  test('같은 날은 한 번만, 다음 날 다시', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    expect(await pets.celebrateToday(), isTrue);
    // 앱을 다시 켠 것처럼 새 서비스로 물어도 같은 날이면 false
    final again = PetService(db, PointService(db, () => now), () => now);
    expect(await again.celebrateToday(), isFalse);
    now = DateTime(2026, 12, 10, 0, 1);
    expect(await pets.celebrateToday(), isTrue);
    final events = await db.select(db.petEvents).get();
    expect(
      events.where((e) => e.kind == PetEventKind.celebrated).map((e) => e.date),
      ['2026-12-09', '2026-12-10'],
    );
  });

  test('펫을 바꿔도 그날은 다시 축하하지 않는다', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    final dog = await pets.create(speciesId: 'dog', name: '콩');
    expect(await pets.celebrateToday(), isTrue);
    await pets.setActive(dog);
    expect(await pets.celebrateToday(), isFalse);
  });

  test('축하 기록은 일기에 나오지 않는다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    // 입양 이벤트가 있는 날과 다른 날에 축하만 있는 경우
    now = DateTime(2026, 12, 10, 20);
    await pets.celebrateToday();
    final days = await DiaryService(db, () => now).forPet(id);
    expect(days.map((d) => d.date), isNot(contains('2026-12-10')));
  });
}
