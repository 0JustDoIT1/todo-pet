import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/error/app_exception.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/pet_rules.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';

import '../../../helpers/no_taste.dart';
import '../../../helpers/feed.dart';

void main() {
  late AppDatabase db;
  late PointService points;
  late PetService pets;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 25, 9);
    points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
  });
  tearDown(() => db.close());

  /// 테스트용 포인트 지급 (완료 이력 대신 바로 기록).
  Future<void> givePoints(int amount) => db
      .into(db.pointHistory)
      .insert(
        PointHistoryCompanion.insert(
          amount: amount,
          reason: PointReason.completion,
          date: '2026-11-25',
          createdAt: now,
        ),
      );

  Future<Pet> petRow(int id) =>
      (db.select(db.pets)..where((p) => p.id.equals(id))).getSingle();

  test('처음 만든 펫은 초기값 80으로 활성 펫이 된다', () async {
    expect(await pets.activePet(), isNull);
    await pets.create(speciesId: 'cat', name: '나비');

    final view = (await pets.activePet())!;
    expect(view.pet.name, '나비');
    expect(view.hunger, 80);
    expect(view.mood, 80);
    expect(view.pet.stage, 1);
  });

  test('같은 종은 두 번 만들 수 없다', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    await expectLater(
      pets.create(speciesId: 'cat', name: '나비2'),
      throwsA(isA<PetAlreadyOwned>()),
    );
  });

  test('시간이 지나면 읽을 때 줄어든 값이 보이고, DB 저장값은 그대로다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    now = now.add(const Duration(hours: 12));

    expect((await pets.activePet())!.hunger, 30); // 80 - 50
    expect((await petRow(id)).hunger, 80);
  });

  test('먹이를 사면 포인트를 쓰고 보관한다 (PRD 3.5)', () async {
    await givePoints(20);
    await pets.create(speciesId: 'cat', name: '나비');

    expect(await pets.buyFood('basic'), 1);
    expect(await pets.buyFood('basic'), 2);
    expect(await pets.foodStock(), {'basic': 2});
    expect(await points.balance(), 0);
    // 사기만 하고 주지 않았으니 펫은 그대로
    expect((await pets.activePet())!.affection, 0);
  });

  test('가진 먹이를 주면 개수가 줄고 수치·애정도가 오른다', () async {
    await givePoints(20);
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await pets.buyFood('basic');
    await pets.buyFood('basic');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(hunger: Value(50)),
    );

    final result = await pets.feed('basic');
    expect(result.view.hunger, 70);
    expect(result.view.mood, 85);
    expect(result.view.affection, 5);
    expect(await pets.foodStock(), {'basic': 1});
    await pets.feed('basic');
    // 0개가 되면 보관함에서 빠진다
    expect(await pets.foodStock(), isEmpty);
    expect(await points.balance(), 0);
  });

  test('먹이 결과에 오른 배고픔·애정도가 담긴다 (먹는 모습 숫자)', () async {
    await givePoints(10);
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await pets.buyFood('basic');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(hunger: Value(90)),
    );

    final result = await pets.feed('basic');
    // 배고픔은 100을 넘지 않으니 실제로 오른 만큼(10)만
    expect(result.hungerGain, 10);
    expect(result.affectionGain, 5);
  });

  test('가진 먹이가 없으면 줄 수 없고 펫도 그대로다', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    await expectLater(pets.feed('basic'), throwsA(isA<NoFoodInStock>()));
    expect((await pets.activePet())!.affection, 0);
  });

  test('포인트가 모자라면 살 수 없고 보관함도 그대로다', () async {
    await givePoints(5);
    await pets.create(speciesId: 'cat', name: '나비');

    await expectLater(
      pets.buyFood('basic'),
      throwsA(isA<InsufficientPoints>()),
    );
    expect(await pets.foodStock(), isEmpty);
    expect(await points.balance(), 5);
  });

  test('배가 불러도 살 수는 있지만 줄 수는 없고 먹이는 남는다', () async {
    await givePoints(20);
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(hunger: Value(100)),
    );

    await pets.buyFood('basic');
    await expectLater(pets.feed('basic'), throwsA(isA<PetFull>()));
    expect(await pets.foodStock(), {'basic': 1});
    expect(await points.balance(), 10);
  });

  test('애정도 50에 닿는 먹이에서 2단계로 성장한다', () async {
    await givePoints(1000);
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(exp: Value(45), hunger: Value(10)),
    );

    final result = await pets.buyThenFeed('basic');
    expect(result.grewUp, isTrue);
    expect(result.view.pet.stage, 2);
  });

  test('애정도 150에 닿는 먹이에서 3단계로 성장한다 (PRD 3.7)', () async {
    await givePoints(1000);
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(exp: Value(145), stage: Value(2), hunger: Value(10)),
    );

    final result = await pets.buyThenFeed('basic');
    expect(result.grewUp, isTrue);
    expect(result.view.pet.stage, 3);
  });

  test('읽을 때도 애정도로 단계를 다시 계산해 저장한다 (PRD 3.7)', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await (db.update(db.pets)..where((p) => p.id.equals(id))).write(
      const PetsCompanion(exp: Value(160), stage: Value(2)),
    );

    expect((await pets.activePet())!.pet.stage, 3);
    final saved = await (db.select(
      db.pets,
    )..where((p) => p.id.equals(id))).getSingle();
    expect(saved.stage, 3);
    expect((await pets.allPets()).single.stage, 3);
  });

  test('탭은 1시간 쿨타임으로 하루 10회까지만 수치를 올리고, 다음 날 다시 오른다', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    expect(await pets.tap(), isTrue); // 09:00
    expect(await pets.tap(), isFalse); // 바로 다시 누르면 쿨타임

    // 1시간마다 눌러 10회(09:00~18:00)까지 오른다.
    for (var i = 1; i < 10; i++) {
      now = now.add(const Duration(hours: 1));
      expect(await pets.tap(), isTrue);
    }
    now = now.add(const Duration(hours: 1)); // 19:00, 11번째
    expect(await pets.tap(), isFalse);
    final view = (await pets.activePet())!;
    // 10시간 동안 줄어든 기분(-2×10)과 탭으로 오른 기분(+2×10)이 상쇄된다.
    expect(view.mood, 80);
    expect(view.affection, 10);

    now = DateTime(2026, 11, 26, 9);
    expect(await pets.tap(), isTrue);
  });

  test('교체하면 이전 펫은 멈추고, 다시 활성화해도 비활성 기간만큼 줄지 않는다', () async {
    final cat = await pets.create(speciesId: 'cat', name: '나비');
    final dog = await pets.create(speciesId: 'dog', name: '바둑');
    expect((await pets.activePet())!.pet.id, cat);

    now = now.add(const Duration(hours: 6)); // 고양이 80 → 55
    await pets.setActive(dog);
    expect((await petRow(cat)).hunger, 55);

    now = now.add(const Duration(hours: 24)); // 강아지만 시간이 흐른다
    expect((await pets.activePet())!.hunger, 0);
    await pets.setActive(cat);
    expect((await pets.activePet())!.hunger, 55);
  });

  group('입양', () {
    test('400P를 쓰고 새 펫을 만들며, 활성 펫은 그대로다', () async {
      await givePoints(450);
      final cat = await pets.create(speciesId: 'cat', name: '나비');

      final dog = await pets.adopt(speciesId: 'dog', name: '바둑');
      expect(await points.balance(), 50);
      expect((await petRow(dog)).stage, 1);
      expect((await pets.activePet())!.pet.id, cat);
    });

    test('포인트가 모자라면 펫도 만들어지지 않는다', () async {
      await givePoints(299);
      await pets.create(speciesId: 'cat', name: '나비');

      await expectLater(
        pets.adopt(speciesId: 'dog', name: '바둑'),
        throwsA(isA<InsufficientPoints>()),
      );
      expect(await pets.allPets(), hasLength(1));
      expect(await points.balance(), 299);
    });

    test('이미 있는 종이면 포인트를 쓰지 않는다', () async {
      await givePoints(300);
      await pets.create(speciesId: 'cat', name: '나비');

      await expectLater(
        pets.adopt(speciesId: 'cat', name: '나비2'),
        throwsA(isA<PetAlreadyOwned>()),
      );
      expect(await points.balance(), 300);
    });

    test('새 펫(햄스터)도 상점에서 400P로 입양한다 (PRD 3.3)', () async {
      await givePoints(400);
      await pets.create(speciesId: 'cat', name: '나비');
      final id = await pets.adopt(speciesId: 'hamster', name: '햄찌');
      expect((await petRow(id)).speciesId, 'hamster');
      expect(await points.balance(), 0);
    });

    test('시작 종이 아니면 거부한다', () async {
      await givePoints(300);
      await expectLater(
        pets.adopt(speciesId: 'dragon', name: '용용'),
        throwsA(isA<UnknownSpecies>()),
      );
    });
  });

  test('이름 변경은 1~10자 규칙을 따른다', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    await pets.rename(id, ' 치즈 ');
    expect((await petRow(id)).name, '치즈');
    await expectLater(pets.rename(id, ''), throwsA(isA<InvalidPetName>()));
  });

  test('펫이 없으면 먹이·탭은 PetNotFound', () async {
    await expectLater(pets.feed('basic'), throwsA(isA<PetNotFound>()));
    await expectLater(pets.tap(), throwsA(isA<PetNotFound>()));
  });

  test('표정은 현재 수치로 정해진다', () async {
    await pets.create(speciesId: 'cat', name: '나비');
    expect((await pets.activePet())!.expression, PetExpression.happy); // 기분 80

    now = now.add(const Duration(hours: 12)); // 배고픔 30
    expect((await pets.activePet())!.expression, PetExpression.hungry);
  });
}
