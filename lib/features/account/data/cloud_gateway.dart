import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/error/app_exception.dart';
import '../domain/cloud_backup_rules.dart';

/// 로그인한 사용자.
class CloudUser {
  const CloudUser({required this.uid, this.email});

  final String uid;

  /// 설정 화면에 보여줄 계정 이메일. 로그에는 남기지 않는다.
  final String? email;
}

/// 서버에 있는 백업 1개.
class RemoteBackup {
  const RemoteBackup({
    required this.json,
    required this.schemaVersion,
    required this.createdAt,
  });

  /// 내보내기 파일과 같은 JSON.
  final String json;
  final int schemaVersion;
  final DateTime createdAt;
}

/// 로그인. 테스트에서는 가짜로 바꾼다.
abstract interface class CloudAccount {
  /// 지금 로그인한 사용자. 없으면 null.
  CloudUser? get currentUser;

  /// 로그인 상태가 바뀔 때마다.
  Stream<CloudUser?> userChanges();

  /// Google 로그인. 사용자가 창을 닫으면 null.
  Future<CloudUser?> signInWithGoogle();

  Future<void> signOut();

  /// 계정을 지운다 (서버 백업은 그 전에 지운다).
  Future<void> deleteAccount();
}

/// 계정별 백업 저장소. 테스트에서는 가짜로 바꾼다.
abstract interface class CloudBackupStore {
  Future<RemoteBackup?> fetch(String uid);

  /// 있던 백업을 덮어쓴다.
  Future<void> save(String uid, RemoteBackup backup);

  Future<void> delete(String uid);
}

/// Firebase Authentication + Google 로그인 (PRD 3.17).
class FirebaseCloudAccount implements CloudAccount {
  FirebaseCloudAccount([FirebaseAuth? auth, GoogleSignIn? google])
    : _auth = auth ?? FirebaseAuth.instance,
      _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _ready;

  static CloudUser? _user(User? u) =>
      u == null ? null : CloudUser(uid: u.uid, email: u.email);

  /// Android는 google-services.json의 웹 클라이언트 id를 자동으로 쓴다.
  Future<void> _init() => _ready ??= _google.initialize();

  @override
  CloudUser? get currentUser => _user(_auth.currentUser);

  @override
  Stream<CloudUser?> userChanges() => _auth.authStateChanges().map(_user);

  @override
  Future<CloudUser?> signInWithGoogle() async {
    try {
      await _init();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const CloudRequestFailed();
      final result = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return _user(result.user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      debugPrint('Google 로그인 실패: ${e.code}');
      throw const CloudRequestFailed();
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase 로그인 실패: ${e.code}');
      throw const CloudRequestFailed();
    }
  }

  @override
  Future<void> signOut() async {
    await _init();
    await _auth.signOut();
    await _google.signOut();
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw const NotSignedIn();
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      // 로그인한 지 오래되면 Firebase가 다시 로그인하라고 한다. 다시 로그인하고 한 번 더.
      if (e.code != 'requires-recent-login') rethrow;
      await _init();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const CloudRequestFailed();
      await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      await user.delete();
    }
    await _google.signOut();
  }
}

/// Cloud Firestore `backups/{uid}` 문서 하나에 압축한 백업을 둔다 (PRD 3.17).
/// 보안 규칙은 본인 문서만 읽고 쓰게 한다 (firebase/firestore.rules).
class FirestoreBackupStore implements CloudBackupStore {
  FirestoreBackupStore([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('backups').doc(uid);

  /// 압축한 백업 바이트 (gzip). 문서 한도를 넘으면 [CloudBackupTooLarge].
  static Uint8List compress(String json) {
    final bytes = Uint8List.fromList(gzip.encode(utf8.encode(json)));
    if (bytes.length > CloudBackupRules.maxBytes) {
      throw const CloudBackupTooLarge();
    }
    return bytes;
  }

  static String decompress(List<int> bytes) => utf8.decode(gzip.decode(bytes));

  @override
  Future<RemoteBackup?> fetch(String uid) async {
    final snap = await _guard(() => _doc(uid).get());
    final data = snap.data();
    if (data == null) return null;
    final bytes = (data['data'] as Blob).bytes;
    return RemoteBackup(
      json: decompress(bytes),
      schemaVersion: data['schemaVersion'] as int,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  @override
  Future<void> save(String uid, RemoteBackup backup) {
    final data = compress(backup.json);
    return _guard(
      () => _doc(uid).set({
        'app': 'todopet',
        'schemaVersion': backup.schemaVersion,
        'createdAt': Timestamp.fromDate(backup.createdAt),
        'data': Blob(data),
      }),
    );
  }

  @override
  Future<void> delete(String uid) => _guard(() => _doc(uid).delete());

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      debugPrint('Firestore 실패: ${e.code}');
      throw const CloudRequestFailed();
    }
  }
}
