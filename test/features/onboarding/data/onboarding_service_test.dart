import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/error/app_exception.dart';
import 'package:todo_pet/features/onboarding/data/onboarding_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';

import '../../../helpers/no_taste.dart';

void main() {
  late AppDatabase db;
  late OnboardingService onboarding;
  late PetService pets;
  late TodoService todos;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    DateTime now() => DateTime(2026, 11, 25, 9);
    final points = PointService(db, now);
    pets = PetService(db, points, now, noTaste);
    todos = TodoService(db, points, now);
    onboarding = OnboardingService(db, pets);
  });
  tearDown(() => db.close());

  test('마치면 펫을 저장하고 완료로 표시한다. 할일은 만들지 않는다 (PRD F6)', () async {
    expect(await onboarding.isDone(), isFalse);

    await onboarding.finish(speciesId: 'rabbit', petName: '토토');

    expect(await onboarding.isDone(), isTrue);
    expect((await pets.activePet())!.pet.name, '토토');
    expect(await todos.todayList(), isEmpty);
  });

  test('펫 이름이 잘못되면 완료로 표시하지 않는다 (한 트랜잭션)', () async {
    await expectLater(
      onboarding.finish(speciesId: 'cat', petName: ''),
      throwsA(isA<InvalidPetName>()),
    );
    expect(await onboarding.isDone(), isFalse);
    expect(await pets.activePet(), isNull);
  });
}
