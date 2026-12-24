import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/pet/domain/pet_event_kind.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/rewards/data/reward_service.dart';
import 'package:todo_pet/features/rewards/domain/challenge_rules.dart';
import 'package:todo_pet/features/rewards/domain/footprint_reason.dart';
import 'package:todo_pet/features/rewards/domain/mission_rules.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';
import 'package:todo_pet/features/shop/domain/theme_set_rules.dart';
import 'package:todo_pet/core/date/date_key.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

/// 주간 목표·시작 미션·업적·발자국 (PRD 3.23~3.25).
void main() {
  late AppDatabase db;
  late PointService points;
  late PetService pets;
  late TodoService todos;
  late RewardService rewards;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 16, 9); // 수요일, 주 시작 12-14
    points = PointService(db, () => now);
    pets = PetService(db, points, () => now, noTaste);
    todos = TodoService(db, points, () => now, pets);
    rewards = RewardService(db, () => now);
  });
  tearDown(() => db.close());

  Future<int> addTodo(String title, {String? category}) => todos.add(
    TodoDraft(
      type: TodoType.oneTime,
      title: title,
      date: dateOf(now),
      categoryId: category,
    ),
  );

  Future<void> completeMany(int n, {String? category}) async {
    for (var i = 0; i < n; i++) {
      await todos.complete(await addTodo('할 일 $i', category: category));
    }
  }

  Future<void> setFirstUsed(String date) => db
      .update(db.userProfile)
      .write(UserProfileCompanion(firstUsedDate: Value(date)));

  Future<int> specialFood() async =>
      (await (db.select(
        db.foodStock,
      )..where((f) => f.foodId.equals('special'))).getSingleOrNull())?.count ??
      0;

  test('처음 쓰는 주의 목표는 7, 지난 주 기록이 있으면 평균 × 1.1', () async {
    await setFirstUsed('2026-12-16');
    expect((await rewards.ensureWeek()).target, 7);

    // 다음 주 월요일: 지난 주 완료 10개 → 11
    await completeMany(10);
    now = DateTime(2026, 12, 21, 9);
    final next = await rewards.ensureWeek();
    expect(next.weekStart, '2026-12-21');
    expect(next.target, 11);
  });

  test('목표를 채우면 발자국 2·특별 먹이 1을 한 번만 받는다(취소해도 그대로)', () async {
    await rewards.ensureWeek(); // 목표 7
    await completeMany(6);
    expect((await rewards.sync()).weeklyAchieved, isFalse);
    final last = await addTodo('마지막');
    await todos.complete(last);

    final first = await rewards.sync();
    expect(first.weeklyAchieved, isTrue);
    expect(await specialFood(), 1);
    final week = await rewards.weekProgress();
    expect(week.done, 7);
    expect(week.achieved, isTrue);

    await todos.cancel(last);
    expect((await rewards.sync()).weeklyAchieved, isFalse);
    expect(await specialFood(), 1);
    final weekly = await (db.select(
      db.footprintHistory,
    )..where((f) => f.reason.equalsValue(FootprintReason.weekly))).get();
    expect(weekly.single.amount, 2);
  });

  test('목표는 주에 한 번만 바꾸고, 낮추면 바로 달성될 수 있다', () async {
    await completeMany(5);
    expect(await rewards.adjustTarget(3), isTrue); // 5로 올려 맞춤
    expect((await rewards.weekProgress()).target, 5);
    expect(await rewards.adjustTarget(20), isFalse);
    expect((await rewards.sync()).weeklyAchieved, isTrue);
  });

  test('시작 미션: 해 둔 것은 바로 달성, 하나마다 발자국 1', () async {
    await completeMany(3); // 할 일 3개 만들기 + 첫 완료
    final result = await rewards.sync();
    expect(result.missions, [StartMission.createTodos, StartMission.firstDone]);
    expect(await rewards.doneMissionKeys(), {
      StartMission.createTodos.key,
      StartMission.firstDone.key,
    });
    // 다시 확인해도 두 번 주지 않는다
    expect((await rewards.sync()).missions, isEmpty);
    expect(await rewards.balance(), 2);
  });

  test('업적: 기준을 넘으면 발자국과 칭호, 고른 칭호를 저장한다', () async {
    await completeMany(10, category: 'health');
    final result = await rewards.sync();
    expect([for (final a in result.achievements) a.id], ['done_10']);
    // 미션 2(할 일 3개·첫 완료) + 업적 1 + 주간 목표(7개) 2
    expect(result.weeklyAchieved, isTrue);
    expect(result.footprints, 5);
    expect(await rewards.balance(), 5);

    final statuses = await rewards.achievementStatuses();
    final health = statuses.firstWhere((s) => s.def.id == 'cat_health');
    expect(health.progress, 10);
    expect(health.achieved, isFalse);

    await rewards.setTitle('ach:done_10');
    expect(await rewards.titleKey(), 'ach:done_10');
    // 달성하지 않은 업적은 칭호로 고를 수 없다
    await rewards.setTitle('ach:done_50');
    expect(await rewards.titleKey(), 'ach:done_10');
    await rewards.setTitle(null);
    expect(await rewards.titleKey(), isNull);
  });

  test('우정 레벨 기록마다 발자국 1, 같은 레벨은 한 번만', () async {
    final id = await pets.create(speciesId: 'cat', name: '나비');
    for (final level in ['1', '2']) {
      await db
          .into(db.petEvents)
          .insert(
            PetEventsCompanion.insert(
              petId: id,
              kind: PetEventKind.friendLevel,
              value: Value(level),
              date: '2026-12-16',
              createdAt: now,
            ),
          );
    }
    expect((await rewards.sync()).friendLevels, 2);
    expect((await rewards.sync()).friendLevels, 0);
  });

  test('주간 도전을 채우면 발자국 1을 한 번만 받는다 (PRD 3.29)', () async {
    // '상' 난이도 도전이 있는 주를 찾는다(주 시작일로 정해짐).
    var week = '2026-12-14';
    while (!ChallengeRules.forWeek(
      week,
    ).any((c) => c.kind == ChallengeKind.hard)) {
      week = addDays(week, 7);
    }
    final p = week.split('-').map(int.parse).toList();
    now = DateTime(p[0], p[1], p[2], 9); // 월요일 9시(아침, 펫이 없으면 낮이 기준)
    for (var i = 0; i < 2; i++) {
      await todos.complete(
        await todos.add(
          TodoDraft(
            type: TodoType.oneTime,
            title: '어려운 $i',
            date: dateOf(now),
            difficulty: Difficulty.high,
          ),
        ),
      );
    }
    final first = await rewards.sync();
    expect(first.challenges.map((c) => c.kind), [ChallengeKind.hard]);
    expect(first.challengeAll, isFalse);
    final status = await rewards.challengeStatuses();
    expect(
      status.firstWhere((c) => c.challenge.kind == ChallengeKind.hard).done,
      isTrue,
    );
    expect((await rewards.sync()).challenges, isEmpty);
    final rows = await (db.select(
      db.footprintHistory,
    )..where((f) => f.reason.equalsValue(FootprintReason.challenge))).get();
    expect(rows.single.refKey, ChallengeRules.key(week, ChallengeKind.hard));
  });

  test('테마를 다 모으면 발자국 3 + 칭호, 한 번만 (PRD 3.30)', () async {
    final cafe = ThemeSetRules.ofTheme(ItemTheme.cafe)!;
    for (final i in cafe.items) {
      await db
          .into(db.ownedItems)
          .insert(
            OwnedItemsCompanion.insert(
              itemId: i.id,
              kind: i.kind,
              acquiredAt: now,
            ),
          );
    }
    final first = await rewards.sync();
    expect(first.themeSets.map((s) => s.id), ['cafe']);
    expect(await rewards.doneThemeSetKeys(), {'set:cafe'});
    expect((await rewards.sync()).themeSets, isEmpty);
    final titles = await rewards.earnedTitles();
    expect(titles.map((t) => t.title), contains('카페 단골'));
    await rewards.setTitle('set:cafe');
    expect(await rewards.titleKey(), 'set:cafe');
  });
}

String dateOf(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
