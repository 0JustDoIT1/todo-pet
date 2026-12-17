import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';

/// 데이터 초기화 (PRD 3.11): 할일·포인트·펫·아이템·프리즈·설정을 모두 지우고
/// 처음 설치한 상태(프로필 1행, 온보딩 전)로 되돌린다. 한 트랜잭션이라 중간에 실패하면
/// 아무것도 지워지지 않는다.
class DataResetService {
  DataResetService(this._db);

  final AppDatabase _db;

  Future<void> resetAll() => _db.transaction(() async {
    await deleteAllUserData(_db);
    // DB를 처음 만들 때와 같은 빈 프로필 1행 (온보딩 전, 설정은 기본값)
    await _db.into(_db.userProfile).insert(const UserProfileCompanion());
  });
}

/// 모든 표의 행을 지운다(프로필 포함). 초기화·가져오기가 트랜잭션 안에서 부른다.
Future<void> deleteAllUserData(AppDatabase db) async {
  // 다른 표를 가리키는(외래 키) 표부터 지운다.
  await db.delete(db.petEvents).go();
  await db.delete(db.pointHistory).go();
  await db.delete(db.checklistItems).go();
  await db.delete(db.todoOccurrences).go();
  await db.delete(db.todos).go();
  await db.delete(db.ownedItems).go();
  await db.delete(db.streakFreezes).go();
  await db.delete(db.foodStock).go();
  await db.delete(db.footprintHistory).go();
  await db.delete(db.weeklyGoals).go();
  await db.delete(db.achievements).go();
  await db.delete(db.dexSeen).go();
  await db.delete(db.userProfile).go();
  await db.delete(db.pets).go();
}

final dataResetServiceProvider = Provider<DataResetService>(
  (ref) => DataResetService(ref.watch(appDatabaseProvider)),
);
