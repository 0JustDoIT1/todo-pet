// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;
import 'generated/schema_v9.dart' as v9;
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v11.dart' as v11;
import 'generated/schema_v12.dart' as v12;
import 'generated/schema_v13.dart' as v13;
import 'generated/schema_v14.dart' as v14;
import 'generated/schema_v15.dart' as v15;
import 'generated/schema_v16.dart' as v16;
import 'generated/schema_v17.dart' as v17;
import 'generated/schema_v18.dart' as v18;
import 'generated/schema_v19.dart' as v19;
import 'generated/schema_v20.dart' as v20;
import 'generated/schema_v21.dart' as v21;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // v1 사용자 데이터(펫·프로필·할일·포인트)가 v4까지 올라가도 그대로 남고,
  // 새 컬럼은 비어 있는지 확인한다.
  test('v1 → v4: 기존 데이터를 유지하고 새 컬럼은 비어 있다', () async {
    const created = 1764000000;
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 4,
      createOld: v1.DatabaseAtV1.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pets,
          const v1.PetsData(
            id: 1,
            speciesId: 'dog',
            name: 'BoriDog',
            stage: 1,
            exp: 24,
            mood: 40,
            hunger: 30,
            lastUpdatedAt: created,
            tapCount: 3,
            tapDate: '2026-11-30',
          ),
        );
        batch.insert(
          oldDb.userProfile,
          const v1.UserProfileData(
            id: 1,
            activePetId: 1,
            lastProcessedDate: '2026-11-29',
            onboardingDone: 1,
          ),
        );
        batch.insert(
          oldDb.pointHistory,
          const v1.PointHistoryData(
            id: 1,
            amount: 10,
            reason: 'completion',
            date: '2026-11-30',
            createdAt: created,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          const v4.PetsData(
            id: 1,
            speciesId: 'dog',
            name: 'BoriDog',
            stage: 1,
            exp: 24,
            mood: 40,
            hunger: 30,
            lastUpdatedAt: created,
            tapCount: 3,
            tapDate: '2026-11-30',
            lastTapGainAt: null,
          ),
        ]);
        expect(await newDb.select(newDb.userProfile).get(), [
          const v4.UserProfileData(
            id: 1,
            activePetId: 1,
            lastProcessedDate: '2026-11-29',
            onboardingDone: 1,
            equippedBackgroundId: null,
          ),
        ]);
        expect(
          (await newDb.select(newDb.pointHistory).get()).single.amount,
          10,
        );
        expect(await newDb.select(newDb.ownedItems).get(), isEmpty);
        expect(await newDb.select(newDb.streakFreezes).get(), isEmpty);
      },
    );
  });

  // v4 프로필이 v5로 올라가도 그대로 남고, 화면 설정은 기본값(보통·휴대폰 따름)이다.
  test('v4 → v5: 프로필을 유지하고 글씨 크기·테마는 기본값', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.userProfile,
          const v4.UserProfileData(
            id: 1,
            activePetId: null,
            lastProcessedDate: '2026-12-01',
            onboardingDone: 1,
            equippedBackgroundId: 'bg_mint',
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.userProfile).get(), [
          const v5.UserProfileData(
            id: 1,
            activePetId: null,
            lastProcessedDate: '2026-12-01',
            onboardingDone: 1,
            equippedBackgroundId: 'bg_mint',
            textSize: 'normal',
            themeMode: 'system',
          ),
        ]);
      },
    );
  });

  // v5 프로필이 v6으로 올라가도 그대로 남고, 알림은 모두 켜짐·기본 시각, 권한은 아직 묻지 않음.
  test('v5 → v6: 프로필을 유지하고 알림 설정은 기본값', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 5,
      newVersion: 6,
      createOld: v5.DatabaseAtV5.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.userProfile,
          const v5.UserProfileData(
            id: 1,
            activePetId: null,
            lastProcessedDate: '2026-12-03',
            onboardingDone: 1,
            equippedBackgroundId: 'bg_mint',
            textSize: 'large',
            themeMode: 'dark',
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.userProfile).get(), [
          const v6.UserProfileData(
            id: 1,
            activePetId: null,
            lastProcessedDate: '2026-12-03',
            onboardingDone: 1,
            equippedBackgroundId: 'bg_mint',
            textSize: 'large',
            themeMode: 'dark',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 1,
            notifyEveningMinute: 1260,
            notifyHabit: 1,
            notifyHabitMinute: 1200,
            notificationAsked: 0,
          ),
        ]);
      },
    );
  });

  // v6 펫이 v7로 올라가도 그대로 남고, 취향은 비어 있다(앱이 처음 읽을 때 정함).
  test('v6 → v7: 펫을 유지하고 취향은 비어 있음', () async {
    final updated = DateTime(2026, 12, 3, 9);
    await verifier.testWithDataIntegrity(
      oldVersion: 6,
      newVersion: 7,
      createOld: v6.DatabaseAtV6.new,
      createNew: v7.DatabaseAtV7.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pets,
          v6.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '나비',
            stage: 2,
            exp: 70,
            mood: 60,
            hunger: 50,
            lastUpdatedAt: updated.millisecondsSinceEpoch ~/ 1000,
            tapCount: 3,
            tapDate: '2026-12-03',
            lastTapGainAt: null,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          v7.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '나비',
            stage: 2,
            exp: 70,
            mood: 60,
            hunger: 50,
            lastUpdatedAt: updated.millisecondsSinceEpoch ~/ 1000,
            tapCount: 3,
            tapDate: '2026-12-03',
            lastTapGainAt: null,
            favoriteFoodId: null,
            favoriteBackgroundId: null,
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
          ),
        ]);
      },
    );
  });

  // v7 펫이 v8로 올라가도 그대로 남고, 펫 이벤트 표는 비어 있다.
  test('v7 → v8: 펫을 유지하고 펫 이벤트는 비어 있음', () async {
    final updated = DateTime(2026, 12, 4, 9);
    final pet = v7.PetsData(
      id: 1,
      speciesId: 'cat',
      name: '나비',
      stage: 2,
      exp: 70,
      mood: 60,
      hunger: 50,
      lastUpdatedAt: updated.millisecondsSinceEpoch ~/ 1000,
      tapCount: 0,
      tapDate: null,
      lastTapGainAt: null,
      favoriteFoodId: 'snack',
      favoriteBackgroundId: 'bg_default',
      favoriteFoodKnown: 1,
      favoriteBackgroundKnown: 0,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 7,
      newVersion: 8,
      createOld: v7.DatabaseAtV7.new,
      createNew: v8.DatabaseAtV8.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) => batch.insert(oldDb.pets, pet),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          v8.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '나비',
            stage: 2,
            exp: 70,
            mood: 60,
            hunger: 50,
            lastUpdatedAt: updated.millisecondsSinceEpoch ~/ 1000,
            tapCount: 0,
            tapDate: null,
            lastTapGainAt: null,
            favoriteFoodId: 'snack',
            favoriteBackgroundId: 'bg_default',
            favoriteFoodKnown: 1,
            favoriteBackgroundKnown: 0,
          ),
        ]);
        expect(await newDb.select(newDb.petEvents).get(), isEmpty);
      },
    );
  });

  // v8 펫이 v9로 올라가도 그대로 남고, 색상은 비어 있다(기본색).
  test('v8 → v9: 펫을 유지하고 색상은 기본색', () async {
    final updated = DateTime(2026, 12, 7, 9);
    final pet = v8.PetsData(
      id: 1,
      speciesId: 'dog',
      name: '초코',
      stage: 3,
      exp: 320,
      mood: 60,
      hunger: 50,
      lastUpdatedAt: updated.millisecondsSinceEpoch ~/ 1000,
      tapCount: 0,
      tapDate: null,
      lastTapGainAt: null,
      favoriteFoodId: 'basic',
      favoriteBackgroundId: 'bg_mint',
      favoriteFoodKnown: 0,
      favoriteBackgroundKnown: 1,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 8,
      newVersion: 9,
      createOld: v8.DatabaseAtV8.new,
      createNew: v9.DatabaseAtV9.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) => batch.insert(oldDb.pets, pet),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          v9.PetsData(
            id: 1,
            speciesId: 'dog',
            name: '초코',
            stage: 3,
            exp: 320,
            mood: 60,
            hunger: 50,
            lastUpdatedAt: updated.millisecondsSinceEpoch ~/ 1000,
            tapCount: 0,
            tapDate: null,
            lastTapGainAt: null,
            favoriteFoodId: 'basic',
            favoriteBackgroundId: 'bg_mint',
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 1,
            skinId: null,
          ),
        ]);
      },
    );
  });

  // v9 할일이 v10으로 올라가도 그대로 남고, 시각은 비어 있다(시각 없음).
  test('v9 → v10: 할일을 유지하고 시각은 비어 있음', () async {
    final created = DateTime(2026, 12, 8, 9).millisecondsSinceEpoch ~/ 1000;
    final todo = v9.TodosData(
      id: 1,
      type: 'oneTime',
      title: '보고서 쓰기',
      difficulty: 'high',
      categoryId: 'work',
      date: '2026-12-08',
      originalDate: '2026-12-08',
      repeatWeekdays: null,
      startDate: '2026-12-08',
      createdAt: created,
      deletedAt: null,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 9,
      newVersion: 10,
      createOld: v9.DatabaseAtV9.new,
      createNew: v10.DatabaseAtV10.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) => batch.insert(oldDb.todos, todo),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.todos).get(), [
          v10.TodosData(
            id: 1,
            type: 'oneTime',
            title: '보고서 쓰기',
            difficulty: 'high',
            categoryId: 'work',
            date: '2026-12-08',
            originalDate: '2026-12-08',
            repeatWeekdays: null,
            timeMinute: null,
            startDate: '2026-12-08',
            createdAt: created,
            deletedAt: null,
          ),
        ]);
      },
    );
  });

  // v10 프로필이 v11로 올라가도 그대로 남고, 계정·백업 칸은 비어 있다.
  test('v10 → v11: 프로필을 유지하고 처음 쓴 날·백업 시각은 비어 있음', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 10,
      newVersion: 11,
      createOld: v10.DatabaseAtV10.new,
      createNew: v11.DatabaseAtV11.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) => batch.insert(
        oldDb.userProfile,
        const v10.UserProfileData(
          id: 1,
          activePetId: null,
          lastProcessedDate: '2026-12-08',
          onboardingDone: 1,
          equippedBackgroundId: 'bg_mint',
          textSize: 'large',
          themeMode: 'dark',
          notifyMorning: 1,
          notifyMorningMinute: 480,
          notifyEvening: 0,
          notifyEveningMinute: 1260,
          notifyHabit: 1,
          notifyHabitMinute: 1200,
          notificationAsked: 1,
        ),
      ),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.userProfile).get(), [
          const v11.UserProfileData(
            id: 1,
            activePetId: null,
            lastProcessedDate: '2026-12-08',
            onboardingDone: 1,
            equippedBackgroundId: 'bg_mint',
            textSize: 'large',
            themeMode: 'dark',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 0,
            notifyEveningMinute: 1260,
            notifyHabit: 1,
            notifyHabitMinute: 1200,
            notificationAsked: 1,
            firstUsedDate: null,
            cloudBackupAt: null,
            loginPromptShown: 0,
          ),
        ]);
      },
    );
  });

  test('v11 → v12: 기존 데이터를 유지하고 먹이 보관함은 비어 있음', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 11,
      newVersion: 12,
      createOld: v11.DatabaseAtV11.new,
      createNew: v12.DatabaseAtV12.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) => batch.insert(
        oldDb.streakFreezes,
        const v11.StreakFreezesData(date: '2026-12-07', usedAt: 1765100000),
      ),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.streakFreezes).get(), [
          const v12.StreakFreezesData(date: '2026-12-07', usedAt: 1765100000),
        ]);
        expect(await newDb.select(newDb.foodStock).get(), isEmpty);
      },
    );
  });

  test('v12 → v13: 펫을 유지하고 성격은 비어 있음', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 12,
      newVersion: 13,
      createOld: v12.DatabaseAtV12.new,
      createNew: v13.DatabaseAtV13.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) => batch.insert(
        oldDb.pets,
        const v12.PetsData(
          id: 1,
          speciesId: 'cat',
          name: '냥이',
          stage: 2,
          exp: 60,
          mood: 70,
          hunger: 50,
          lastUpdatedAt: 1765100000,
          tapCount: 0,
          favoriteFoodId: 'snack',
          favoriteFoodKnown: 1,
          favoriteBackgroundKnown: 0,
          skinId: 'cat_black',
        ),
      ),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          const v13.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '냥이',
            stage: 2,
            exp: 60,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765100000,
            tapCount: 0,
            favoriteFoodId: 'snack',
            favoriteFoodKnown: 1,
            favoriteBackgroundKnown: 0,
            skinId: 'cat_black',
          ),
        ]);
      },
    );
  });

  // v13 프로필이 v14로 올라가도 그대로 남고, 잠금화면 꾸미기는 꺼져 있다.
  test('v13 → v14: 프로필을 유지하고 잠금화면 꾸미기는 꺼짐', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 13,
      newVersion: 14,
      createOld: v13.DatabaseAtV13.new,
      createNew: v14.DatabaseAtV14.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) => batch.insert(
        oldDb.userProfile,
        const v13.UserProfileData(
          id: 1,
          activePetId: null,
          lastProcessedDate: '2026-12-12',
          onboardingDone: 1,
          equippedBackgroundId: 'bg_sakura',
          textSize: 'normal',
          themeMode: 'system',
          notifyMorning: 1,
          notifyMorningMinute: 480,
          notifyEvening: 1,
          notifyEveningMinute: 1260,
          notifyHabit: 0,
          notifyHabitMinute: 1200,
          notificationAsked: 1,
          firstUsedDate: '2026-12-01',
          cloudBackupAt: 1765500000,
          loginPromptShown: 1,
        ),
      ),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.userProfile).get(), [
          const v14.UserProfileData(
            id: 1,
            activePetId: null,
            lastProcessedDate: '2026-12-12',
            onboardingDone: 1,
            equippedBackgroundId: 'bg_sakura',
            textSize: 'normal',
            themeMode: 'system',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 1,
            notifyEveningMinute: 1260,
            notifyHabit: 0,
            notifyHabitMinute: 1200,
            notificationAsked: 1,
            firstUsedDate: '2026-12-01',
            cloudBackupAt: 1765500000,
            loginPromptShown: 1,

            lockWallpaper: 0,
          ),
        ]);
      },
    );
  });

  // v14 프로필·펫이 v15로 올라가도 그대로 남고, 펫 알림은 켜짐, 좋아하는 할일은 비어 있다.
  test('v14 → v15: 펫 알림은 켜짐, 좋아하는 할일은 비어 있음', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 14,
      newVersion: 15,
      createOld: v14.DatabaseAtV14.new,
      createNew: v15.DatabaseAtV15.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pets,
          const v14.PetsData(
            id: 1,
            speciesId: 'dog',
            name: '멍이',
            stage: 1,
            exp: 10,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765100000,
            tapCount: 0,
            favoriteFoodId: 'basic',
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            personality: 'calm',
          ),
        );
        batch.insert(
          oldDb.userProfile,
          const v14.UserProfileData(
            id: 1,
            activePetId: 1,
            lastProcessedDate: '2026-12-12',
            onboardingDone: 1,
            textSize: 'normal',
            themeMode: 'system',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 0,
            notifyEveningMinute: 1260,
            notifyHabit: 1,
            notifyHabitMinute: 1200,
            notificationAsked: 1,
            loginPromptShown: 0,
            lockWallpaper: 1,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          const v15.PetsData(
            id: 1,
            speciesId: 'dog',
            name: '멍이',
            stage: 1,
            exp: 10,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765100000,
            tapCount: 0,
            favoriteFoodId: 'basic',
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            personality: 'calm',
            favoriteCategoryKnown: 0,
          ),
        ]);
        expect(await newDb.select(newDb.userProfile).get(), [
          const v15.UserProfileData(
            id: 1,
            activePetId: 1,
            lastProcessedDate: '2026-12-12',
            onboardingDone: 1,
            textSize: 'normal',
            themeMode: 'system',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 0,
            notifyEveningMinute: 1260,
            notifyHabit: 1,
            notifyHabitMinute: 1200,
            notificationAsked: 1,
            loginPromptShown: 0,
            lockWallpaper: 1,
            notifyPet: 1,
          ),
        ]);
      },
    );
  });

  // v15 이력·프로필이 v16으로 올라가도 그대로 남고, 결제 번호는 비고 광고 제거는 안 산 상태.
  test('v15 → v16: 결제 번호는 비어 있고 광고 제거는 꺼짐', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 15,
      newVersion: 16,
      createOld: v15.DatabaseAtV15.new,
      createNew: v16.DatabaseAtV16.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pointHistory,
          const v15.PointHistoryData(
            id: 1,
            amount: 10,
            reason: 'completion',
            date: '2026-12-14',
            createdAt: 1765700000,
          ),
        );
        batch.insert(
          oldDb.userProfile,
          const v15.UserProfileData(
            id: 1,
            onboardingDone: 1,
            textSize: 'normal',
            themeMode: 'system',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 1,
            notifyEveningMinute: 1260,
            notifyHabit: 1,
            notifyHabitMinute: 1200,
            notificationAsked: 0,
            loginPromptShown: 0,
            lockWallpaper: 0,
            notifyPet: 1,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pointHistory).get(), [
          const v16.PointHistoryData(
            id: 1,
            amount: 10,
            reason: 'completion',
            date: '2026-12-14',
            createdAt: 1765700000,
          ),
        ]);
        expect(await newDb.select(newDb.userProfile).get(), [
          const v16.UserProfileData(
            id: 1,
            onboardingDone: 1,
            textSize: 'normal',
            themeMode: 'system',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 1,
            notifyEveningMinute: 1260,
            notifyHabit: 1,
            notifyHabitMinute: 1200,
            notificationAsked: 0,
            loginPromptShown: 0,
            lockWallpaper: 0,
            notifyPet: 1,
            adsRemoved: 0,
          ),
        ]);
      },
    );
  });

  // v16 펫이 v17로 올라가도 그대로 남고, 하루 애정도 합계는 0, 생활 시간대는 비어 있음.
  test('v16 → v17: 하루 애정도 합계 0, 생활 시간대 비어 있음', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 16,
      newVersion: 17,
      createOld: v16.DatabaseAtV16.new,
      createNew: v17.DatabaseAtV17.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pets,
          const v16.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '냥이',
            stage: 3,
            exp: 520,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765700000,
            tapCount: 0,
            favoriteFoodId: 'basic',
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            personality: 'calm',
            favoriteCategoryId: 'work',
            favoriteCategoryKnown: 0,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          const v17.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '냥이',
            stage: 3,
            exp: 520,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765700000,
            tapCount: 0,
            favoriteFoodId: 'basic',
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            personality: 'calm',
            favoriteCategoryId: 'work',
            favoriteCategoryKnown: 0,
            foodAffectionToday: 0,
            todoAffectionToday: 0,
          ),
        ]);
      },
    );
  });

  test('v17 → v18: 발자국·주간 목표·업적 표가 비어 있고 칭호 없음', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 17,
      newVersion: 18,
      createOld: v17.DatabaseAtV17.new,
      createNew: v18.DatabaseAtV18.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.userProfile,
          const v17.UserProfileData(
            id: 1,
            onboardingDone: 1,
            textSize: 'normal',
            themeMode: 'system',
            notifyMorning: 1,
            notifyMorningMinute: 480,
            notifyEvening: 1,
            notifyEveningMinute: 1260,
            notifyHabit: 1,
            notifyHabitMinute: 1200,
            notificationAsked: 0,
            loginPromptShown: 0,
            lockWallpaper: 0,
            notifyPet: 1,
            adsRemoved: 1,
          ),
        );
      },
      validateItems: (newDb) async {
        final profile = await newDb.select(newDb.userProfile).getSingle();
        expect(profile.adsRemoved, 1);
        expect(profile.titleId, equals(null));
        expect(await newDb.select(newDb.footprintHistory).get(), isEmpty);
        expect(await newDb.select(newDb.weeklyGoals).get(), isEmpty);
        expect(await newDb.select(newDb.achievements).get(), isEmpty);
      },
    );
  });

  test('v18 → v19: 도감 표가 비어 있고 업적은 그대로', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 18,
      newVersion: 19,
      createOld: v18.DatabaseAtV18.new,
      createNew: v19.DatabaseAtV19.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.achievements,
          const v18.AchievementsData(id: 'ach:done_10', achievedAt: 1765700000),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.dexSeen).get(), isEmpty);
        expect(
          (await newDb.select(newDb.achievements).getSingle()).id,
          'ach:done_10',
        );
      },
    );
  });

  test('v19 → v20: 액세서리·카드 테두리가 비어 있고 색상은 그대로', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 19,
      newVersion: 20,
      createOld: v19.DatabaseAtV19.new,
      createNew: v20.DatabaseAtV20.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pets,
          const v19.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '냥이',
            stage: 3,
            exp: 520,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765700000,
            tapCount: 0,
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            skinId: 'cat_gray',
            favoriteCategoryKnown: 0,
            foodAffectionToday: 0,
            todoAffectionToday: 0,
            lifeTime: 'night',
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          const v20.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '냥이',
            stage: 3,
            exp: 520,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765700000,
            tapCount: 0,
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            skinId: 'cat_gray',
            favoriteCategoryKnown: 0,
            foodAffectionToday: 0,
            todoAffectionToday: 0,
            lifeTime: 'night',
          ),
        ]);
      },
    );
  });

  test('v20 → v21: 펫 꾸밈이 비어 있고 액세서리·테두리는 그대로', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 20,
      newVersion: 21,
      createOld: v20.DatabaseAtV20.new,
      createNew: v21.DatabaseAtV21.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pets,
          const v20.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '냥이',
            stage: 3,
            exp: 520,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765700000,
            tapCount: 0,
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            skinId: 'cat_gray',
            favoriteCategoryKnown: 0,
            foodAffectionToday: 0,
            todoAffectionToday: 0,
            lifeTime: 'night',
            accessoryId: 'acc_star_hat',
            cardFrameId: 'frame_ribbon',
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          const v21.PetsData(
            id: 1,
            speciesId: 'cat',
            name: '냥이',
            stage: 3,
            exp: 520,
            mood: 70,
            hunger: 50,
            lastUpdatedAt: 1765700000,
            tapCount: 0,
            favoriteFoodKnown: 0,
            favoriteBackgroundKnown: 0,
            skinId: 'cat_gray',
            favoriteCategoryKnown: 0,
            foodAffectionToday: 0,
            todoAffectionToday: 0,
            lifeTime: 'night',
            accessoryId: 'acc_star_hat',
            cardFrameId: 'frame_ribbon',
          ),
        ]);
      },
    );
  });
}
