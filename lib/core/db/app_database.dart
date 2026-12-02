import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/points/domain/point_reason.dart';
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
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [executor]를 넘기지 않으면 기기의 'todo_pet' DB를 연다. 테스트는 메모리 DB를 넘긴다.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'todo_pet'));

  // 스키마를 바꾸면 버전을 올리고 `dart run drift_dev make-migrations`를 실행한다.
  @override
  int get schemaVersion => 5;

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
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
