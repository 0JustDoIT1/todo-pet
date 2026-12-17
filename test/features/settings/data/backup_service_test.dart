import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/error/app_exception.dart';
import 'package:todo_pet/features/onboarding/data/onboarding_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/points/domain/point_reason.dart';
import 'package:todo_pet/features/rewards/domain/footprint_reason.dart';
import 'package:todo_pet/features/settings/data/backup_service.dart';
import 'package:todo_pet/features/settings/data/settings_service.dart';
import 'package:todo_pet/features/settings/domain/display_settings.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

DateTime now() => DateTime(2026, 12, 3, 9);

/// 모든 표를 채운다: 온보딩(펫·프로필), 체크리스트·반복 할일, 완료(회차·포인트),
/// 아이템(놓은 소품 포함), 프리즈, 설정.
Future<void> fill(AppDatabase db, {required String petName}) async {
  final points = PointService(db, now);
  final pets = PetService(db, points, now, noTaste);
  final todos = TodoService(db, points, now);
  await OnboardingService(db, pets).finish(speciesId: 'cat', petName: petName);
  await todos.add(
    const TodoDraft(
      type: TodoType.checklist,
      title: '장보기',
      date: '2026-12-03',
      items: ['우유', '빵'],
    ),
  );
  await todos.add(
    const TodoDraft(
      type: TodoType.repeat,
      title: '물',
      repeatWeekdays: TodoRules.everyDay,
      timeMinute: 7 * 60,
    ),
  );
  final habit = (await todos.todayList()).firstWhere(
    (t) => t.todo.type == TodoType.repeat,
  );
  await todos.complete(habit.todo.id);
  await db
      .into(db.pointHistory)
      .insert(
        PointHistoryCompanion.insert(
          amount: -60,
          reason: PointReason.values.last,
          date: '2026-12-03',
          itemId: const Value('prop_cushion'),
          createdAt: now(),
        ),
      );
  await db
      .into(db.ownedItems)
      .insert(
        OwnedItemsCompanion.insert(
          itemId: 'prop_cushion',
          kind: ItemKind.prop,
          acquiredAt: now(),
          placedX: const Value(0.25),
          placedY: const Value(0.75),
        ),
      );
  await db
      .into(db.streakFreezes)
      .insert(StreakFreezesCompanion.insert(date: '2026-12-02', usedAt: now()));
  await db
      .into(db.foodStock)
      .insert(FoodStockCompanion.insert(foodId: 'snack', count: 3));
  await SettingsService(db).setTheme(ThemeSetting.dark);
}

/// 표마다 모든 행.
Future<List<List<DataClass>>> dump(AppDatabase db) async => [
  await db.select(db.todos).get(),
  await db.select(db.checklistItems).get(),
  await db.select(db.todoOccurrences).get(),
  await db.select(db.pointHistory).get(),
  await db.select(db.pets).get(),
  await db.select(db.userProfile).get(),
  await db.select(db.ownedItems).get(),
  await db.select(db.streakFreezes).get(),
  await db.select(db.petEvents).get(),
  await db.select(db.foodStock).get(),
];

void main() {
  late AppDatabase source;
  late AppDatabase target;

  // 내보내는 DB와 받는 DB를 일부러 따로(메모리 DB 2개) 연다.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('파일 이름은 날짜를 담는다', () {
    expect(
      BackupService.fileName(DateTime(2026, 1, 5)),
      'todopet_backup_20260105.json',
    );
  });

  test('내보낸 파일을 가져오면 모든 표가 똑같아지고 원래 데이터는 사라진다 (PRD 3.11)', () async {
    await fill(source, petName: '나비');
    await fill(target, petName: '다른펫');
    await target
        .into(target.streakFreezes)
        .insert(
          StreakFreezesCompanion.insert(date: '2026-11-30', usedAt: now()),
        );

    final text = await BackupService(source).exportJson(now());
    final json = jsonDecode(text) as Map<String, dynamic>;
    expect(json['app'], 'todopet');
    expect(json['schemaVersion'], source.schemaVersion);

    final service = BackupService(target);
    await service.restore(service.parse(text));

    final expected = await dump(source);
    expect(expected.every((rows) => rows.isNotEmpty), isTrue);
    expect(await dump(target), expected);
    expect(
      (await PetService(
        target,
        PointService(target, now),
        now,
        noTaste,
      ).activePet())?.pet.name,
      '나비',
    );
  });

  group('이 앱 파일이 아니면 거절하고 지금 데이터를 그대로 둔다', () {
    for (final (name, text) in [
      ('JSON이 아님', 'hello'),
      ('다른 앱 파일', '{"app": "other", "format": 1, "schemaVersion": 7}'),
      ('표가 빠짐', '{"app": "todopet", "format": 1, "schemaVersion": 7}'),
      ('목록이 아님', '[1, 2]'),
    ]) {
      test(name, () async {
        await fill(target, petName: '나비');
        final before = await dump(target);
        expect(
          () => BackupService(target).parse(text),
          throwsA(isA<InvalidBackupFile>()),
        );
        expect(await dump(target), before);
      });
    }

    test('행의 값 타입이 다름', () async {
      await fill(source, petName: '나비');
      final json =
          jsonDecode(await BackupService(source).exportJson(now()))
              as Map<String, dynamic>;
      ((json['tables'] as Map)['pets'] as List).first['stage'] = '일';
      expect(
        () => BackupService(target).parse(jsonEncode(json)),
        throwsA(isA<InvalidBackupFile>()),
      );
    });

    test('프로필이 1행이 아님', () async {
      final json =
          jsonDecode(await BackupService(source).exportJson(now()))
              as Map<String, dynamic>;
      (json['tables'] as Map)['user_profile'] = [];
      expect(
        () => BackupService(target).parse(jsonEncode(json)),
        throwsA(isA<InvalidBackupFile>()),
      );
    });
  });

  test('v5 앱에서 내보낸 파일도 받고, 알림 설정은 기본값으로 채운다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v5 파일 모양: 알림 설정·취향 키와 펫 이벤트 표가 없다
    json['schemaVersion'] = 5;
    (json['tables'] as Map).remove('pet_events');
    final profile =
        ((json['tables'] as Map)['user_profile'] as List).single
            as Map<String, dynamic>;
    profile.removeWhere((k, _) => k.startsWith('notif'));
    for (final pet in (json['tables'] as Map)['pets'] as List) {
      (pet as Map<String, dynamic>).removeWhere(
        (k, _) => k.startsWith('favorite'),
      );
    }

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    final p = await target.select(target.userProfile).getSingle();
    expect(p.themeMode, ThemeSetting.dark);
    expect(p.notifyMorning && p.notifyEvening && p.notifyHabit, isTrue);
    expect(
      [p.notifyMorningMinute, p.notifyEveningMinute, p.notifyHabitMinute],
      [480, 1260, 1200],
    );
    expect(p.notificationAsked, isFalse);
    // v7 취향은 비어 있다(앱이 처음 읽을 때 정함)
    final pet = await target.select(target.pets).getSingle();
    expect(pet.favoriteFoodId, isNull);
    expect(pet.favoriteFoodKnown, isFalse);
    // v8 펫 이벤트는 빈 표로 받는다
    expect(await target.select(target.petEvents).get(), isEmpty);
  });

  test('v9 앱에서 내보낸 파일도 받고, 할일 시각은 비어 있다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v9 파일 모양: 할일에 시각 키가 없다
    json['schemaVersion'] = 9;
    for (final todo in (json['tables'] as Map)['todos'] as List) {
      (todo as Map<String, dynamic>).remove('timeMinute');
    }

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    final todos = await target.select(target.todos).get();
    expect(todos, hasLength(2));
    expect(todos.map((t) => t.timeMinute), everyElement(isNull));
  });

  test('v11 앱에서 내보낸 파일도 받고, 가진 먹이는 없이 시작한다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v11 파일 모양: 먹이 보관함 표가 없다
    json['schemaVersion'] = 11;
    (json['tables'] as Map).remove('food_stock');

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    expect(await target.select(target.foodStock).get(), isEmpty);
    expect(await target.select(target.pets).get(), hasLength(1));
  });

  test('v12 앱에서 내보낸 파일도 받고, 성격은 비워 둔다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v12 파일 모양: 펫에 성격 키가 없다
    json['schemaVersion'] = 12;
    for (final pet in (json['tables'] as Map)['pets'] as List) {
      (pet as Map<String, dynamic>).remove('personality');
    }

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    final pet = await target.select(target.pets).getSingle();
    expect(pet.personality, isNull);
  });

  test('v13 앱에서 내보낸 파일도 받고, 잠금화면 꾸미기는 꺼져 있다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v13 파일 모양: 프로필에 잠금화면 꾸미기 키가 없다
    json['schemaVersion'] = 13;
    for (final p in (json['tables'] as Map)['user_profile'] as List) {
      (p as Map<String, dynamic>).remove('lockWallpaper');
    }

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    final profile = await target.select(target.userProfile).getSingle();
    expect(profile.lockWallpaper, isFalse);
  });

  test('v14 앱에서 내보낸 파일도 받고, 펫 알림은 켜짐·좋아하는 할일은 비워 둔다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v14 파일 모양: 프로필에 펫 알림, 펫에 좋아하는 할일 키가 없다
    json['schemaVersion'] = 14;
    final tables = json['tables'] as Map;
    for (final p in tables['user_profile'] as List) {
      (p as Map<String, dynamic>).remove('notifyPet');
    }
    for (final pet in tables['pets'] as List) {
      (pet as Map<String, dynamic>)
        ..remove('favoriteCategoryId')
        ..remove('favoriteCategoryKnown');
    }

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    final profile = await target.select(target.userProfile).getSingle();
    expect(profile.notifyPet, isTrue);
    final pet = await target.select(target.pets).getSingle();
    expect(pet.favoriteCategoryId, isNull);
    expect(pet.favoriteCategoryKnown, isFalse);
  });

  test('v15 앱에서 내보낸 파일도 받고, 결제 번호는 비고 광고 제거는 꺼져 있다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v15 파일 모양: 이력에 결제 번호, 프로필에 광고 제거 키가 없다
    json['schemaVersion'] = 15;
    final tables = json['tables'] as Map;
    for (final h in tables['point_history'] as List) {
      (h as Map<String, dynamic>).remove('purchaseId');
    }
    for (final p in tables['user_profile'] as List) {
      (p as Map<String, dynamic>).remove('adsRemoved');
    }

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    final profile = await target.select(target.userProfile).getSingle();
    expect(profile.adsRemoved, isFalse);
    expect(
      (await target.select(target.pointHistory).get()).map((h) => h.purchaseId),
      everyElement(isNull),
    );
  });

  test('광고 제거를 산 파일도 되살리면 꺼진 채로 받는다 (구매 복원으로 켬, PRD 3.20)', () async {
    await fill(source, petName: '나비');
    await source
        .update(source.userProfile)
        .write(const UserProfileCompanion(adsRemoved: Value(true)));
    final service = BackupService(target);
    await service.restore(
      service.parse(await BackupService(source).exportJson(now())),
    );
    final profile = await target.select(target.userProfile).getSingle();
    expect(profile.adsRemoved, isFalse);
  });

  test('잠금화면 꾸미기를 켠 파일도 되살리면 꺼진 채로 받는다 (PRD 3.19)', () async {
    await fill(source, petName: '나비');
    await source
        .update(source.userProfile)
        .write(const UserProfileCompanion(lockWallpaper: Value(true)));

    final service = BackupService(target);
    await service.restore(
      service.parse(await BackupService(source).exportJson(now())),
    );

    final profile = await target.select(target.userProfile).getSingle();
    expect(profile.lockWallpaper, isFalse);
  });

  test('v5보다 오래된 파일은 이 앱 파일로 보지 않는다', () async {
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    json['schemaVersion'] = 4;
    expect(
      () => BackupService(target).parse(jsonEncode(json)),
      throwsA(isA<InvalidBackupFile>()),
    );
  });

  test('더 새 버전 앱에서 만든 파일은 거절한다', () async {
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    for (final key in ['schemaVersion', 'format']) {
      final newer = Map<String, dynamic>.of(json)
        ..[key] = (json[key] as int) + 1;
      expect(
        () => BackupService(target).parse(jsonEncode(newer)),
        throwsA(isA<BackupFromNewerApp>()),
      );
    }
  });

  test('넣다가 실패하면 지금 데이터가 그대로 남는다', () async {
    await fill(source, petName: '나비');
    await fill(target, petName: '다른펫');
    final before = await dump(target);
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // 같은 아이템을 두 번 (기본 키 중복)
    final items = (json['tables'] as Map)['owned_items'] as List;
    items.add(items.first);

    final service = BackupService(target);
    final backup = service.parse(jsonEncode(json));
    await expectLater(
      service.restore(backup),
      throwsA(isA<InvalidBackupFile>()),
    );
    expect(await dump(target), before);
  });

  test('v16 앱에서 내보낸 파일도 받고, 하루 애정도 합계는 0, 생활 시간대는 비어 있다', () async {
    await fill(source, petName: '나비');
    final json =
        jsonDecode(await BackupService(source).exportJson(now()))
            as Map<String, dynamic>;
    // v16 파일 모양: 펫에 하루 애정도·생활 시간대 키가 없다
    json['schemaVersion'] = 16;
    final tables = json['tables'] as Map;
    for (final p in tables['pets'] as List) {
      (p as Map<String, dynamic>)
        ..remove('affectionDate')
        ..remove('foodAffectionToday')
        ..remove('todoAffectionToday')
        ..remove('lifeTime')
        ..remove('lifeTimeChangedOn');
    }

    final service = BackupService(target);
    await service.restore(service.parse(jsonEncode(json)));

    final pet = await target.select(target.pets).getSingle();
    expect(pet.affectionDate, isNull);
    expect(pet.foodAffectionToday, 0);
    expect(pet.todoAffectionToday, 0);
    expect(pet.lifeTime, isNull);
    expect(pet.lifeTimeChangedOn, isNull);
  });

  test('발자국·주간 목표·업적·칭호도 그대로 되살리고, v17 파일은 빈 채로 받는다', () async {
    await fill(source, petName: '나비');
    final at = now();
    await source
        .into(source.footprintHistory)
        .insert(
          FootprintHistoryCompanion.insert(
            amount: 2,
            reason: FootprintReason.weekly,
            refKey: 'weekly:2026-12-14',
            date: '2026-12-16',
            createdAt: at,
          ),
        );
    await source
        .into(source.weeklyGoals)
        .insert(
          WeeklyGoalsCompanion.insert(weekStart: '2026-12-14', target: 7),
        );
    await source
        .into(source.achievements)
        .insert(
          AchievementsCompanion.insert(id: 'ach:done_10', achievedAt: at),
        );
    await source
        .update(source.userProfile)
        .write(const UserProfileCompanion(titleId: Value('ach:done_10')));

    final text = await BackupService(source).exportJson(now());
    final service = BackupService(target);
    await service.restore(service.parse(text));
    expect(
      (await target.select(target.footprintHistory).getSingle()).refKey,
      'weekly:2026-12-14',
    );
    expect((await target.select(target.weeklyGoals).getSingle()).target, 7);
    expect(
      (await target.select(target.achievements).getSingle()).id,
      'ach:done_10',
    );
    expect(
      (await target.select(target.userProfile).getSingle()).titleId,
      'ach:done_10',
    );

    // v17 파일 모양: 새 표와 칭호 키가 없다
    final json = jsonDecode(text) as Map<String, dynamic>;
    json['schemaVersion'] = 17;
    final tables = json['tables'] as Map;
    tables
      ..remove('footprint_history')
      ..remove('weekly_goals')
      ..remove('achievements');
    for (final p in tables['user_profile'] as List) {
      (p as Map<String, dynamic>).remove('titleId');
    }
    await service.restore(service.parse(jsonEncode(json)));
    expect(await target.select(target.footprintHistory).get(), isEmpty);
    expect(await target.select(target.weeklyGoals).get(), isEmpty);
    expect(await target.select(target.achievements).get(), isEmpty);
    expect(
      (await target.select(target.userProfile).getSingle()).titleId,
      isNull,
    );
  });

  test('도감에서 본 모션을 되살리고, v18 파일은 빈 채로 받는다', () async {
    await fill(source, petName: '나비');
    await source
        .into(source.dexSeen)
        .insert(
          DexSeenCompanion.insert(
            speciesId: 'cat',
            kind: 'move',
            value: 'groom',
            seenAt: now(),
          ),
        );
    final text = await BackupService(source).exportJson(now());
    final service = BackupService(target);
    await service.restore(service.parse(text));
    expect((await target.select(target.dexSeen).getSingle()).value, 'groom');

    final json = jsonDecode(text) as Map<String, dynamic>;
    json['schemaVersion'] = 18;
    (json['tables'] as Map).remove('dex_seen');
    await service.restore(service.parse(jsonEncode(json)));
    expect(await target.select(target.dexSeen).get(), isEmpty);
  });

  test('입은 액세서리·카드 테두리를 되살리고, v19 파일은 안 입은 채로 받는다', () async {
    await fill(source, petName: '나비');
    await source
        .update(source.pets)
        .write(
          const PetsCompanion(
            accessoryId: Value('acc_red_scarf'),
            cardFrameId: Value('frame_star'),
          ),
        );
    final text = await BackupService(source).exportJson(now());
    final service = BackupService(target);
    await service.restore(service.parse(text));
    final pet = await target.select(target.pets).getSingle();
    expect(pet.accessoryId, 'acc_red_scarf');
    expect(pet.cardFrameId, 'frame_star');

    final json = jsonDecode(text) as Map<String, dynamic>;
    json['schemaVersion'] = 19;
    for (final row in (json['tables'] as Map)['pets'] as List) {
      (row as Map)
        ..remove('accessoryId')
        ..remove('cardFrameId');
    }
    await service.restore(service.parse(jsonEncode(json)));
    final old = await target.select(target.pets).getSingle();
    expect(old.accessoryId, equals(null));
    expect(old.cardFrameId, equals(null));
  });
}
