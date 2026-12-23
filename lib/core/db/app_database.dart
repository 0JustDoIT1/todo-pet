import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/pet/domain/pet_event_kind.dart';
import '../../features/points/domain/point_reason.dart';
import '../../features/rewards/domain/footprint_reason.dart';
import '../../features/settings/domain/display_settings.dart';
import '../../features/shop/domain/shop_items.dart';
import '../../features/todo/domain/todo_enums.dart';
import 'app_database.steps.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Todos,
    ChecklistItems,
    TodoOccurrences,
    PointHistory,
    Pets,
    UserProfile,
    OwnedItems,
    StreakFreezes,
    PetEvents,
    FoodStock,
    FootprintHistory,
    WeeklyGoals,
    Achievements,
    DexSeen,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [executor]를 넘기지 않으면 기기의 'todo_pet' DB를 연다. 테스트는 메모리 DB를 넘긴다.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'todo_pet'));

  // 스키마를 바꾸면 버전을 올리고 `dart run drift_dev make-migrations`를 실행한다.
  @override
  int get schemaVersion => 21;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(userProfile).insert(const UserProfileCompanion());
    },
    // 버전마다 한 목적만 (docs/modules/db.md). 모두 추가만 해서 기존 데이터는 그대로다.
    onUpgrade: stepByStep(
      // v2: 아이템·꾸미기
      from1To2: (m, schema) async {
        await m.addColumn(
          schema.userProfile,
          schema.userProfile.equippedBackgroundId,
        );
        await m.createTable(schema.ownedItems);
      },
      // v3: 프리즈
      from2To3: (m, schema) async {
        await m.createTable(schema.streakFreezes);
      },
      // v4: 탭 쿨타임
      from3To4: (m, schema) async {
        await m.addColumn(schema.pets, schema.pets.lastTapGainAt);
      },
      // v5: 화면 설정(글씨 크기·테마)
      from4To5: (m, schema) async {
        await m.addColumn(schema.userProfile, schema.userProfile.textSize);
        await m.addColumn(schema.userProfile, schema.userProfile.themeMode);
      },
      // v6: 알림 설정(종류별 켜짐·시각, 권한을 물었는지)
      from5To6: (m, schema) async {
        final p = schema.userProfile;
        await m.addColumn(p, p.notifyMorning);
        await m.addColumn(p, p.notifyMorningMinute);
        await m.addColumn(p, p.notifyEvening);
        await m.addColumn(p, p.notifyEveningMinute);
        await m.addColumn(p, p.notifyHabit);
        await m.addColumn(p, p.notifyHabitMinute);
        await m.addColumn(p, p.notificationAsked);
      },
      // v7: 펫 취향(좋아하는 먹이·배경과 알게 됐는지)
      from6To7: (m, schema) async {
        final p = schema.pets;
        await m.addColumn(p, p.favoriteFoodId);
        await m.addColumn(p, p.favoriteBackgroundId);
        await m.addColumn(p, p.favoriteFoodKnown);
        await m.addColumn(p, p.favoriteBackgroundKnown);
      },
      // v8: 펫 이벤트(일기장)
      from7To8: (m, schema) async {
        await m.createTable(schema.petEvents);
        await m.createIndex(schema.petEventsPet);
      },
      // v9: 펫 색상
      from8To9: (m, schema) async {
        await m.addColumn(schema.pets, schema.pets.skinId);
      },
      // v10: 할일 시각
      from9To10: (m, schema) async {
        await m.addColumn(schema.todos, schema.todos.timeMinute);
      },
      // v11: 계정·클라우드 백업(처음 쓴 날, 마지막 백업 시각, 로그인 안내)
      from10To11: (m, schema) async {
        final p = schema.userProfile;
        await m.addColumn(p, p.firstUsedDate);
        await m.addColumn(p, p.cloudBackupAt);
        await m.addColumn(p, p.loginPromptShown);
      },
      // v12: 먹이 보관
      from11To12: (m, schema) async {
        await m.createTable(schema.foodStock);
      },
      from12To13: (m, schema) async {
        await m.addColumn(schema.pets, schema.pets.personality);
      },
      // v14: 잠금화면 꾸미기 켜짐
      from13To14: (m, schema) async {
        await m.addColumn(schema.userProfile, schema.userProfile.lockWallpaper);
      },
      // v15: 펫 알림 켜짐, 좋아하는 할일 카테고리
      from14To15: (m, schema) async {
        await m.addColumn(schema.userProfile, schema.userProfile.notifyPet);
        await m.addColumn(schema.pets, schema.pets.favoriteCategoryId);
        await m.addColumn(schema.pets, schema.pets.favoriteCategoryKnown);
      },
      // v16: 산 포인트의 결제 번호, 광고 제거
      from15To16: (m, schema) async {
        await m.addColumn(schema.pointHistory, schema.pointHistory.purchaseId);
        await m.addColumn(schema.userProfile, schema.userProfile.adsRemoved);
      },
      // v17: 하루 애정도 상한, 생활 시간대
      from16To17: (m, schema) async {
        await m.addColumn(schema.pets, schema.pets.affectionDate);
        await m.addColumn(schema.pets, schema.pets.foodAffectionToday);
        await m.addColumn(schema.pets, schema.pets.todoAffectionToday);
        await m.addColumn(schema.pets, schema.pets.lifeTime);
        await m.addColumn(schema.pets, schema.pets.lifeTimeChangedOn);
      },
      // v18: 주간 목표·업적·발자국 (PRD 3.23~3.25)
      from17To18: (m, schema) async {
        await m.createTable(schema.footprintHistory);
        await m.createTable(schema.weeklyGoals);
        await m.createTable(schema.achievements);
        await m.addColumn(schema.userProfile, schema.userProfile.titleId);
      },
      // v19: 도감에서 본 모션 (PRD 3.26)
      from18To19: (m, schema) async {
        await m.createTable(schema.dexSeen);
      },
      // v20: 펫 액세서리·카드 테두리 (PRD 3.25·3.27)
      from19To20: (m, schema) async {
        await m.addColumn(schema.pets, schema.pets.accessoryId);
        await m.addColumn(schema.pets, schema.pets.cardFrameId);
      },
      // v21: 펫 꾸밈(걸음 자국·주변 반짝임·생각 풍선·전용 자리)
      from20To21: (m, schema) async {
        await m.addColumn(schema.pets, schema.pets.trailId);
        await m.addColumn(schema.pets, schema.pets.auraId);
        await m.addColumn(schema.pets, schema.pets.bubbleId);
        await m.addColumn(schema.pets, schema.pets.bedPropId);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
