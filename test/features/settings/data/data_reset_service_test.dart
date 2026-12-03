import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/onboarding/data/onboarding_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/settings/data/data_reset_service.dart';
import 'package:todo_pet/features/settings/data/settings_service.dart';
import 'package:todo_pet/features/settings/domain/display_settings.dart';
import 'package:todo_pet/features/shop/data/item_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('초기화하면 모든 사용자 데이터가 지워지고 처음 설치한 상태가 된다 (PRD 3.11)', () async {
    DateTime now() => DateTime(2026, 12, 3, 9);
    final points = PointService(db, now);
    final pets = PetService(db, points, now, noTaste);
    final todos = TodoService(db, points, now);
    final onboarding = OnboardingService(db, pets);
    final settings = SettingsService(db);

    // 온보딩, 할일(체크리스트·반복), 완료 포인트, 아이템, 설정을 채운다
    await onboarding.finish(speciesId: 'cat', petName: '나비');
    final id = await todos.add(
      const TodoDraft(
        type: TodoType.checklist,
        title: '장보기',
        date: '2026-12-03',
        items: ['우유'],
      ),
    );
    await todos.add(
      const TodoDraft(
        type: TodoType.repeat,
        title: '물',
        repeatWeekdays: TodoRules.everyDay,
      ),
    );
    final habit = (await todos.todayList()).firstWhere(
      (t) => t.todo.type == TodoType.repeat,
    );
    await todos.complete(habit.todo.id);
    expect(await points.balance(), greaterThan(0));
    await ItemService(db, points, pets, now).buyFreeze().catchError((_) {});
    await settings.setTheme(ThemeSetting.dark);
    expect(id, isPositive);

    await DataResetService(db).resetAll();

    expect(await onboarding.isDone(), isFalse);
    expect(await pets.activePet(), isNull);
    expect(await db.select(db.pets).get(), isEmpty);
    expect(await db.select(db.todos).get(), isEmpty);
    expect(await db.select(db.checklistItems).get(), isEmpty);
    expect(await db.select(db.todoOccurrences).get(), isEmpty);
    expect(await db.select(db.pointHistory).get(), isEmpty);
    expect(await db.select(db.ownedItems).get(), isEmpty);
    expect(await db.select(db.streakFreezes).get(), isEmpty);
    expect(await points.balance(), 0);
    expect(await settings.watch().first, (
      textSize: TextSizeSetting.normal,
      theme: ThemeSetting.system,
    ));
    // 프로필은 정확히 1행
    expect(await db.select(db.userProfile).get(), hasLength(1));
  });
}
