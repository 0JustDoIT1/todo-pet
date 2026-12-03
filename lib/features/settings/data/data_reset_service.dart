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
    // 다른 표를 가리키는(외래 키) 표부터 지운다.
    await _db.delete(_db.pointHistory).go();
    await _db.delete(_db.checklistItems).go();
    await _db.delete(_db.todoOccurrences).go();
    await _db.delete(_db.todos).go();
    await _db.delete(_db.ownedItems).go();
    await _db.delete(_db.streakFreezes).go();
    await _db.delete(_db.userProfile).go();
    await _db.delete(_db.pets).go();
    // DB를 처음 만들 때와 같은 빈 프로필 1행 (온보딩 전, 설정은 기본값)
    await _db.into(_db.userProfile).insert(const UserProfileCompanion());
  });
}

final dataResetServiceProvider = Provider<DataResetService>(
  (ref) => DataResetService(ref.watch(appDatabaseProvider)),
);
