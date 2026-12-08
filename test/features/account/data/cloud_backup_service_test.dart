import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/core/error/app_exception.dart';
import 'package:todo_pet/features/account/data/cloud_backup_service.dart';
import 'package:todo_pet/features/account/data/cloud_gateway.dart';
import 'package:todo_pet/features/onboarding/data/onboarding_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/settings/data/backup_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

/// 휴대폰 로그인 대신.
class FakeAccount implements CloudAccount {
  CloudUser? user;
  bool cancel = false;
  int deleted = 0;

  @override
  CloudUser? get currentUser => user;

  @override
  Stream<CloudUser?> userChanges() => Stream.value(user);

  @override
  Future<CloudUser?> signInWithGoogle() async =>
      cancel ? null : user = const CloudUser(uid: 'u1', email: 'a@b.c');

  @override
  Future<void> signOut() async => user = null;

  @override
  Future<void> deleteAccount() async {
    deleted++;
    user = null;
  }
}

/// 서버 대신 계정별 백업을 메모리에 둔다.
class FakeStore implements CloudBackupStore {
  final docs = <String, RemoteBackup>{};
  bool fail = false;

  @override
  Future<RemoteBackup?> fetch(String uid) async => docs[uid];

  @override
  Future<void> save(String uid, RemoteBackup backup) async {
    if (fail) throw const CloudRequestFailed();
    docs[uid] = backup;
  }

  @override
  Future<void> delete(String uid) async => docs.remove(uid);
}

void main() {
  late AppDatabase db;
  late FakeAccount account;
  late FakeStore store;
  late CloudBackupService service;
  var clock = DateTime(2026, 12, 8, 9);
  DateTime now() => clock;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  Future<void> onboard(AppDatabase db, String name) async {
    final points = PointService(db, now);
    await OnboardingService(
      db,
      PetService(db, points, now, noTaste),
    ).finish(speciesId: 'cat', petName: name);
  }

  CloudBackupService serviceFor(AppDatabase db) =>
      CloudBackupService(db, BackupService(db), account, store, now);

  setUp(() async {
    clock = DateTime(2026, 12, 8, 9);
    db = AppDatabase(NativeDatabase.memory());
    account = FakeAccount();
    store = FakeStore();
    service = serviceFor(db);
    await onboard(db, '나비');
  });
  tearDown(() => db.close());

  test('Firebase가 없으면 쓸 수 없고, 로그인 안내도 없다', () async {
    final off = CloudBackupService(db, BackupService(db), null, null, now);
    expect(off.available, isFalse);
    expect(await off.loginPromptDue(), isFalse);
    expect(await off.autoBackupIfDue(), isFalse);
    expect(off.signIn, throwsA(isA<CloudUnavailable>()));
  });

  test('처음 쓴 날을 한 번만 채우고, 3일째에 로그인 안내를 한 번 보인다 (PRD 3.17)', () async {
    await service.markFirstUse();
    clock = DateTime(2026, 12, 9, 9);
    await service.markFirstUse(); // 바뀌지 않는다
    expect(await service.loginPromptDue(), isFalse); // 2일째
    clock = DateTime(2026, 12, 10, 9);
    expect(await service.loginPromptDue(), isTrue); // 3일째
    await service.markLoginPromptShown();
    expect(await service.loginPromptDue(), isFalse);
  });

  test('로그인하고 지금 백업하면 서버에 내보내기와 같은 내용이 올라간다', () async {
    final r = await service.signIn();
    expect(r!.user.uid, 'u1');
    expect(r.remote, isNull);
    final at = await service.backupNow();
    final saved = store.docs['u1']!;
    expect(saved.createdAt, at);
    expect(saved.schemaVersion, db.schemaVersion);
    expect(service.parse(saved).pets.single.name, '나비');
    expect(await service.lastBackupAt(), at);
  });

  test('로그인 창을 닫으면 아무것도 하지 않는다', () async {
    account.cancel = true;
    expect(await service.signIn(), isNull);
    expect(service.backupNow, throwsA(isA<NotSignedIn>()));
  });

  test('자동 백업은 이 기기에서 한 번 백업한 뒤부터 하루 한 번만', () async {
    await service.signIn();
    // 로그인만 하고 아직 백업·되살리기를 안 했으면 서버를 덮어쓰지 않는다
    expect(await service.autoBackupIfDue(), isFalse);
    await service.backupNow();
    clock = DateTime(2026, 12, 8, 22);
    expect(await service.autoBackupIfDue(), isFalse); // 오늘 이미 함
    clock = DateTime(2026, 12, 9, 8);
    expect(await service.autoBackupIfDue(), isTrue);
    expect(store.docs['u1']!.createdAt, clock);
  });

  test('자동 백업이 실패해도 오류를 밖으로 던지지 않는다', () async {
    await service.signIn();
    await service.backupNow();
    store.fail = true;
    clock = DateTime(2026, 12, 9, 8);
    expect(await service.autoBackupIfDue(), isFalse);
  });

  test('새 기기에서 로그인하면 서버 백업을 받아 통째로 되살린다', () async {
    // 이전 기기: 할일을 만들고 백업
    final points = PointService(db, now);
    await TodoService(db, points, now).add(
      const TodoDraft(type: TodoType.oneTime, title: '보고서', date: '2026-12-08'),
    );
    await service.signIn();
    await service.backupNow();
    await service.signOut();

    // 새 기기: 다른 펫으로 시작
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await onboard(other, '초코');
    final fresh = serviceFor(other);
    final r = await fresh.signIn();
    expect(r!.remote, isNotNull);
    await fresh.restore(fresh.parse(r.remote!));

    expect((await other.select(other.pets).getSingle()).name, '나비');
    expect(await other.select(other.todos).get(), hasLength(1));
    // 되살린 뒤에는 자동 백업이 다시 돈다
    expect(await fresh.lastBackupAt(), clock);
  });

  test('로그아웃하면 기기 데이터는 그대로, 자동 백업은 멈춘다', () async {
    await service.signIn();
    await service.backupNow();
    await service.signOut();
    expect(service.user, isNull);
    expect(await service.lastBackupAt(), isNull);
    expect((await db.select(db.pets).getSingle()).name, '나비');
    expect(await service.autoBackupIfDue(), isFalse);
  });

  test('계정을 지우면 서버 백업도 지운다 (기기 데이터는 그대로)', () async {
    await service.signIn();
    await service.backupNow();
    await service.deleteAccount();
    expect(store.docs, isEmpty);
    expect(account.deleted, 1);
    expect((await db.select(db.pets).getSingle()).name, '나비');
  });
}
