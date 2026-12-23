import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import 'data_reset_service.dart';

/// 데이터 내보내기·가져오기 (PRD 3.11). 모든 표를 JSON 파일 하나로 만들고,
/// 그 파일로 지금 데이터를 통째로 바꾼다.
///
/// 파일 모양: `{"app": "todopet", "format": 1, "schemaVersion": 7, "exportedAt": …,
/// "tables": {"todos": [...], ...}}`. 행은 Drift 데이터 클래스의 toJson 그대로다.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const appId = 'todopet';

  /// 파일 형식 버전. 파일 모양(겉 구조)이 바뀌면 올린다.
  static const formatVersion = 1;

  /// 내보낸 파일 이름 (예: todopet_backup_20261203.json).
  static String fileName(DateTime now) {
    String two(int v) => v.toString().padLeft(2, '0');
    return 'todopet_backup_${now.year}${two(now.month)}${two(now.day)}.json';
  }

  /// 모든 표를 JSON 문자열로 만든다.
  Future<String> exportJson(DateTime now) async {
    List<Map<String, dynamic>> rows(List<DataClass> list) => [
      for (final r in list) r.toJson(),
    ];
    final tables = <String, Object>{
      'todos': rows(await _db.select(_db.todos).get()),
      'checklist_items': rows(await _db.select(_db.checklistItems).get()),
      'todo_occurrences': rows(await _db.select(_db.todoOccurrences).get()),
      'point_history': rows(await _db.select(_db.pointHistory).get()),
      'pets': rows(await _db.select(_db.pets).get()),
      'user_profile': rows(await _db.select(_db.userProfile).get()),
      'owned_items': rows(await _db.select(_db.ownedItems).get()),
      'streak_freezes': rows(await _db.select(_db.streakFreezes).get()),
      'pet_events': rows(await _db.select(_db.petEvents).get()),
      'food_stock': rows(await _db.select(_db.foodStock).get()),
      'footprint_history': rows(await _db.select(_db.footprintHistory).get()),
      'weekly_goals': rows(await _db.select(_db.weeklyGoals).get()),
      'achievements': rows(await _db.select(_db.achievements).get()),
      'dex_seen': rows(await _db.select(_db.dexSeen).get()),
    };
    return jsonEncode({
      'app': appId,
      'format': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': now.toIso8601String(),
      'tables': tables,
    });
  }

  /// 파일 내용을 읽어 검사한다. DB는 건드리지 않는다.
  /// 이 앱 파일이 아니면 [InvalidBackupFile], 더 새 버전 앱 파일이면 [BackupFromNewerApp].
  Backup parse(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      throw const InvalidBackupFile();
    }
    if (decoded is! Map<String, dynamic> || decoded['app'] != appId) {
      throw const InvalidBackupFile();
    }
    final format = decoded['format'];
    final schema = decoded['schemaVersion'];
    if (format is! int || schema is! int) throw const InvalidBackupFile();
    if (format > formatVersion || schema > _db.schemaVersion) {
      throw const BackupFromNewerApp();
    }
    // 내보내기는 v5에서 처음 생겼다. 그보다 오래된 파일은 없다.
    if (schema < 5) throw const InvalidBackupFile();

    try {
      final tables = decoded['tables'] as Map<String, dynamic>;
      _upgrade(tables, from: schema);
      List<T> read<T>(String key, T Function(Map<String, dynamic>) fromJson) =>
          [
            for (final r in tables[key] as List)
              fromJson(r as Map<String, dynamic>),
          ];
      final backup = Backup(
        todos: read('todos', Todo.fromJson),
        checklistItems: read('checklist_items', ChecklistItem.fromJson),
        todoOccurrences: read('todo_occurrences', TodoOccurrence.fromJson),
        pointHistory: read('point_history', PointHistoryData.fromJson),
        pets: read('pets', Pet.fromJson),
        userProfile: read('user_profile', UserProfileData.fromJson),
        ownedItems: read('owned_items', OwnedItem.fromJson),
        streakFreezes: read('streak_freezes', StreakFreeze.fromJson),
        petEvents: read('pet_events', PetEvent.fromJson),
        foodStock: read('food_stock', FoodStockData.fromJson),
        footprintHistory: read(
          'footprint_history',
          FootprintHistoryData.fromJson,
        ),
        weeklyGoals: read('weekly_goals', WeeklyGoal.fromJson),
        achievements: read('achievements', Achievement.fromJson),
        dexSeen: read('dex_seen', DexSeenData.fromJson),
      );
      // 프로필은 항상 1행(id = 1)
      if (backup.userProfile.length != 1 || backup.userProfile.single.id != 1) {
        throw const InvalidBackupFile();
      }
      return backup;
    } on AppException {
      rethrow;
    } catch (_) {
      // 키가 없거나 타입이 맞지 않음(TypeError 등)
      throw const InvalidBackupFile();
    }
  }

  /// 예전 버전 파일의 행을 지금 모양으로 바꾼다. 스키마를 올릴 때마다 한 단계씩 더한다.
  static void _upgrade(Map<String, dynamic> tables, {required int from}) {
    if (from < 6) {
      // v6: 알림 설정. DB 마이그레이션과 같은 기본값(모두 켜짐, 권한은 아직 안 물음)
      for (final row in tables['user_profile'] as List) {
        (row as Map<String, dynamic>)
          ..putIfAbsent('notifyMorning', () => true)
          ..putIfAbsent('notifyMorningMinute', () => 8 * 60)
          ..putIfAbsent('notifyEvening', () => true)
          ..putIfAbsent('notifyEveningMinute', () => 21 * 60)
          ..putIfAbsent('notifyHabit', () => true)
          ..putIfAbsent('notifyHabitMinute', () => 20 * 60)
          ..putIfAbsent('notificationAsked', () => false);
      }
    }
    if (from < 7) {
      // v7: 펫 취향. 비워 두면 앱이 처음 읽을 때 무작위로 정한다.
      for (final row in tables['pets'] as List) {
        (row as Map<String, dynamic>)
          ..putIfAbsent('favoriteFoodId', () => null)
          ..putIfAbsent('favoriteBackgroundId', () => null)
          ..putIfAbsent('favoriteFoodKnown', () => false)
          ..putIfAbsent('favoriteBackgroundKnown', () => false);
      }
    }
    if (from < 8) {
      // v8: 펫 이벤트(일기장). 예전 파일에는 없어서 빈 표로 받는다.
      tables.putIfAbsent('pet_events', () => <Object>[]);
    }
    if (from < 9) {
      // v9: 펫 색상. 비워 두면 기본색.
      for (final row in tables['pets'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('skinId', () => null);
      }
    }
    if (from < 10) {
      // v10: 할일 시각. 비워 두면 시각 없음.
      for (final row in tables['todos'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('timeMinute', () => null);
      }
    }
    if (from < 11) {
      // v11: 계정·클라우드 백업. 처음 쓴 날은 앱을 열 때 채운다.
      for (final row in tables['user_profile'] as List) {
        (row as Map<String, dynamic>)
          ..putIfAbsent('firstUsedDate', () => null)
          ..putIfAbsent('cloudBackupAt', () => null)
          ..putIfAbsent('loginPromptShown', () => false);
      }
    }
    if (from < 12) {
      // v12: 먹이 보관. 예전 파일은 가진 먹이 없이 시작한다.
      tables.putIfAbsent('food_stock', () => <Object>[]);
    }
    if (from < 13) {
      // v13: 펫 성격. 비워 두면 앱을 열 때 정한다.
      for (final row in tables['pets'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('personality', () => null);
      }
    }
    if (from < 14) {
      // v14: 잠금화면 꾸미기. 예전 파일은 꺼진 채로 받는다.
      for (final row in tables['user_profile'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('lockWallpaper', () => false);
      }
    }
    if (from < 15) {
      // v15: 펫 알림은 켜진 채로, 좋아하는 할일은 비워 두면 앱을 열 때 정한다.
      for (final row in tables['user_profile'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('notifyPet', () => true);
      }
      for (final row in tables['pets'] as List) {
        (row as Map<String, dynamic>)
          ..putIfAbsent('favoriteCategoryId', () => null)
          ..putIfAbsent('favoriteCategoryKnown', () => false);
      }
    }
    if (from < 16) {
      // v16: 산 포인트의 결제 번호, 광고 제거. 예전 파일에는 산 포인트가 없다.
      for (final row in tables['point_history'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('purchaseId', () => null);
      }
      for (final row in tables['user_profile'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('adsRemoved', () => false);
      }
    }
    if (from < 17) {
      // v17: 하루 애정도 상한은 0부터, 생활 시간대는 비워 두면 계열 처음 시간대.
      for (final row in tables['pets'] as List) {
        (row as Map<String, dynamic>)
          ..putIfAbsent('affectionDate', () => null)
          ..putIfAbsent('foodAffectionToday', () => 0)
          ..putIfAbsent('todoAffectionToday', () => 0)
          ..putIfAbsent('lifeTime', () => null)
          ..putIfAbsent('lifeTimeChangedOn', () => null);
      }
    }
    if (from < 18) {
      // v18: 발자국·주간 목표·업적은 빈 채로, 칭호 없음. 이미 해 둔 업적·미션은
      // 앱을 열 때 기록을 보고 채운다(PRD 3.24).
      tables
        ..putIfAbsent('footprint_history', () => <Object>[])
        ..putIfAbsent('weekly_goals', () => <Object>[])
        ..putIfAbsent('achievements', () => <Object>[]);
      for (final row in tables['user_profile'] as List) {
        (row as Map<String, dynamic>).putIfAbsent('titleId', () => null);
      }
    }
    if (from < 19) {
      // v19: 도감에서 본 모션은 빈 채로 시작한다.
      tables.putIfAbsent('dex_seen', () => <Object>[]);
    }
    if (from < 20) {
      // v20: 액세서리·카드 테두리는 안 입은 채로.
      for (final row in tables['pets'] as List) {
        (row as Map<String, dynamic>)
          ..putIfAbsent('accessoryId', () => null)
          ..putIfAbsent('cardFrameId', () => null);
      }
    }
    if (from < 21) {
      // v21: 펫 꾸밈은 없는 채로.
      for (final row in tables['pets'] as List) {
        (row as Map<String, dynamic>)
          ..putIfAbsent('trailId', () => null)
          ..putIfAbsent('auraId', () => null)
          ..putIfAbsent('bubbleId', () => null)
          ..putIfAbsent('bedPropId', () => null);
      }
    }
  }

  /// 지금 데이터를 모두 지우고 [backup]으로 바꾼다. 한 트랜잭션이라 중간에 실패하면
  /// 지금 데이터가 그대로 남고 [InvalidBackupFile]을 던진다.
  Future<void> restore(Backup backup) async {
    try {
      await _db.transaction(() async {
        await deleteAllUserData(_db);
        Future<void> put<T extends Table, D>(
          TableInfo<T, D> table,
          List<Insertable<D>> rows,
        ) async {
          for (final r in rows) {
            await _db.into(table).insert(r);
          }
        }

        // 다른 표를 가리키는(외래 키) 표는 가리키는 대상 다음에 넣는다.
        await put(_db.todos, backup.todos);
        await put(_db.checklistItems, backup.checklistItems);
        await put(_db.todoOccurrences, backup.todoOccurrences);
        await put(_db.pointHistory, backup.pointHistory);
        await put(_db.pets, backup.pets);
        // 잠금화면 꾸미기는 이 휴대폰 배경을 바꾸는 설정이라, 되살릴 때는 늘 꺼진 채로 받는다.
        // 광고 제거는 파일이 아니라 스토어 구매로만 켠다(설정 '구매 복원', 앱을 켤 때 확인).
        await put(_db.userProfile, [
          for (final p in backup.userProfile)
            p.copyWith(lockWallpaper: false, adsRemoved: false),
        ]);
        await put(_db.ownedItems, backup.ownedItems);
        await put(_db.streakFreezes, backup.streakFreezes);
        await put(_db.petEvents, backup.petEvents);
        await put(_db.foodStock, backup.foodStock);
        await put(_db.footprintHistory, backup.footprintHistory);
        await put(_db.weeklyGoals, backup.weeklyGoals);
        await put(_db.achievements, backup.achievements);
        await put(_db.dexSeen, backup.dexSeen);
      });
    } on AppException {
      rethrow;
    } catch (_) {
      // 같은 id가 두 번 있거나 가리키는 행이 없는 등 DB 규칙 위반
      throw const InvalidBackupFile();
    }
  }
}

/// 검사를 마친 내보내기 파일 내용.
class Backup {
  const Backup({
    required this.todos,
    required this.checklistItems,
    required this.todoOccurrences,
    required this.pointHistory,
    required this.pets,
    required this.userProfile,
    required this.ownedItems,
    required this.streakFreezes,
    required this.petEvents,
    required this.foodStock,
    required this.footprintHistory,
    required this.weeklyGoals,
    required this.achievements,
    required this.dexSeen,
  });

  final List<Todo> todos;
  final List<ChecklistItem> checklistItems;
  final List<TodoOccurrence> todoOccurrences;
  final List<PointHistoryData> pointHistory;
  final List<Pet> pets;
  final List<UserProfileData> userProfile;
  final List<OwnedItem> ownedItems;
  final List<StreakFreeze> streakFreezes;
  final List<PetEvent> petEvents;
  final List<FoodStockData> foodStock;
  final List<FootprintHistoryData> footprintHistory;
  final List<WeeklyGoal> weeklyGoals;
  final List<Achievement> achievements;
  final List<DexSeenData> dexSeen;
}

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);
