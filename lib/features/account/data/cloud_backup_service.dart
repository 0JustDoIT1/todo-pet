import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../settings/data/backup_service.dart';
import '../domain/cloud_backup_rules.dart';
import 'cloud_gateway.dart';

/// 계정·클라우드 백업 (PRD 3.17). 백업 내용은 내보내기 파일과 같은 JSON이다.
/// [_account]·[_store]가 없으면(Firebase를 쓸 수 없으면) 로그인·백업은 [CloudUnavailable].
class CloudBackupService {
  CloudBackupService(
    this._db,
    this._backup,
    this._account,
    this._store,
    this._now,
  );

  final AppDatabase _db;
  final BackupService _backup;
  final CloudAccount? _account;
  final CloudBackupStore? _store;
  final DateTime Function() _now;

  /// 클라우드 백업을 쓸 수 있는지 (Firebase 준비됨).
  bool get available => _account != null && _store != null;

  CloudUser? get user => _account?.currentUser;

  Stream<CloudUser?> userChanges() =>
      _account?.userChanges() ?? Stream.value(null);

  Future<UserProfileData> _profile() => _db.select(_db.userProfile).getSingle();

  Future<void> _write(UserProfileCompanion c) =>
      _db.update(_db.userProfile).write(c);

  /// 앱을 열 때: 처음 쓴 날이 비어 있으면 오늘로 채운다 (3일째 안내 기준).
  Future<void> markFirstUse() async {
    final p = await _profile();
    if (p.firstUsedDate == null) {
      await _write(UserProfileCompanion(firstUsedDate: Value(dateKey(_now()))));
    }
  }

  /// 홈에서 로그인 안내를 보일 때인지.
  Future<bool> loginPromptDue() async {
    if (!available) return false;
    final p = await _profile();
    return CloudBackupRules.loginPromptDue(
      signedIn: user != null,
      shown: p.loginPromptShown,
      firstUsedDate: p.firstUsedDate,
      today: dateKey(_now()),
    );
  }

  Future<void> markLoginPromptShown() =>
      _write(const UserProfileCompanion(loginPromptShown: Value(true)));

  /// 마지막으로 이 기기에서 백업·되살리기를 한 시각.
  Future<DateTime?> lastBackupAt() async => (await _profile()).cloudBackupAt;

  ({CloudAccount account, CloudBackupStore store}) _ready() {
    final account = _account;
    final store = _store;
    if (account == null || store == null) throw const CloudUnavailable();
    return (account: account, store: store);
  }

  String _uid() {
    final u = _ready().account.currentUser;
    if (u == null) throw const NotSignedIn();
    return u.uid;
  }

  /// Google 로그인. 창을 닫으면 null. 로그인하면 서버 백업(있으면)을 함께 돌려줘
  /// 되살릴지 물을 수 있게 한다. 로그인 안내는 더 띄우지 않는다.
  Future<({CloudUser user, RemoteBackup? remote})?> signIn() async {
    final c = _ready();
    final u = await c.account.signInWithGoogle();
    if (u == null) return null;
    await markLoginPromptShown();
    return (user: u, remote: await c.store.fetch(u.uid));
  }

  /// 서버에 있는 백업. 없으면 null.
  Future<RemoteBackup?> remote() => _ready().store.fetch(_uid());

  /// 지금 데이터를 서버에 올린다(있던 백업을 덮어씀). 올린 시각을 돌려준다.
  Future<DateTime> backupNow() async {
    final uid = _uid();
    final now = _now();
    await _ready().store.save(
      uid,
      RemoteBackup(
        json: await _backup.exportJson(now),
        schemaVersion: _db.schemaVersion,
        createdAt: now,
      ),
    );
    await _write(UserProfileCompanion(cloudBackupAt: Value(now)));
    return now;
  }

  /// 하루 한 번 자동 백업 (앱을 열거나 나갈 때). 할 때가 아니거나 실패하면 false.
  /// 실패해도 앱 사용은 막지 않는다(다음에 다시 한다).
  Future<bool> autoBackupIfDue() async {
    if (!available) return false;
    try {
      final due = CloudBackupRules.autoBackupDue(
        signedIn: user != null,
        lastBackupAt: await lastBackupAt(),
        now: _now(),
      );
      if (!due) return false;
      await backupNow();
      return true;
    } catch (e) {
      debugPrint('자동 백업 실패: ${e.runtimeType}');
      return false;
    }
  }

  /// 서버 백업 내용을 검사한다. DB는 건드리지 않는다.
  /// 더 새 버전 앱에서 만든 백업이면 [BackupFromNewerApp].
  Backup parse(RemoteBackup remote) => _backup.parse(remote.json);

  /// [backup]으로 지금 데이터를 통째로 바꾼다. 되살린 뒤에는 이 기기도 백업한 것으로 친다
  /// (자동 백업이 다시 돈다). 로그인 안내도 더 띄우지 않는다.
  Future<void> restore(Backup backup) async {
    await _backup.restore(backup);
    await _write(
      UserProfileCompanion(
        cloudBackupAt: Value(_now()),
        loginPromptShown: const Value(true),
      ),
    );
  }

  /// 로그아웃. 기기 데이터는 그대로이고, 다음 로그인 때 다시 되살릴지 묻도록 백업 시각을 비운다.
  Future<void> signOut() async {
    await _ready().account.signOut();
    await _write(const UserProfileCompanion(cloudBackupAt: Value(null)));
  }

  /// 계정 삭제: 서버 백업을 먼저 지우고 계정을 지운다. 기기 데이터는 그대로다.
  Future<void> deleteAccount() async {
    final c = _ready();
    await c.store.delete(_uid());
    await c.account.deleteAccount();
    await _write(const UserProfileCompanion(cloudBackupAt: Value(null)));
  }
}

/// Firebase를 준비했는지. main에서 Firebase.initializeApp 결과로 덮어쓴다.
/// 설정 파일(google-services.json)이 없으면 false라 로그인·백업 칸을 숨긴다.
final cloudAvailableProvider = Provider<bool>((ref) => false);

final cloudAccountProvider = Provider<CloudAccount?>(
  (ref) => ref.watch(cloudAvailableProvider) ? FirebaseCloudAccount() : null,
);

final cloudBackupStoreProvider = Provider<CloudBackupStore?>(
  (ref) => ref.watch(cloudAvailableProvider) ? FirestoreBackupStore() : null,
);

final cloudBackupServiceProvider = Provider<CloudBackupService>(
  (ref) => CloudBackupService(
    ref.watch(appDatabaseProvider),
    ref.watch(backupServiceProvider),
    ref.watch(cloudAccountProvider),
    ref.watch(cloudBackupStoreProvider),
    ref.watch(nowProvider),
  ),
);

/// 로그인 상태 (설정 화면 계정 칸).
final cloudUserProvider = StreamProvider<CloudUser?>(
  (ref) => ref.watch(cloudBackupServiceProvider).userChanges(),
);
