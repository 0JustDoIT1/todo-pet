import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/account/domain/cloud_backup_rules.dart';

void main() {
  final now = DateTime(2026, 12, 8, 9);

  group('자동 백업 (PRD 3.17)', () {
    test('로그인했고 오늘 아직 안 했으면 한다', () {
      expect(
        CloudBackupRules.autoBackupDue(
          signedIn: true,
          lastBackupAt: DateTime(2026, 12, 7, 23, 59),
          now: now,
        ),
        isTrue,
      );
    });

    test('오늘 이미 했으면 안 한다 (하루 한 번)', () {
      expect(
        CloudBackupRules.autoBackupDue(
          signedIn: true,
          lastBackupAt: DateTime(2026, 12, 8, 0, 1),
          now: now,
        ),
        isFalse,
      );
    });

    test('로그인하지 않았거나, 이 기기에서 백업·되살리기를 한 적 없으면 안 한다', () {
      expect(
        CloudBackupRules.autoBackupDue(
          signedIn: false,
          lastBackupAt: DateTime(2026, 12, 1),
          now: now,
        ),
        isFalse,
      );
      // 새 기기에서 막 로그인했거나 데이터 초기화 뒤: 서버 백업을 덮어쓰지 않는다
      expect(
        CloudBackupRules.autoBackupDue(
          signedIn: true,
          lastBackupAt: null,
          now: now,
        ),
        isFalse,
      );
    });
  });

  group('로그인 안내 (PRD 3.17)', () {
    bool due({
      bool signedIn = false,
      bool shown = false,
      String? first = '2026-12-06',
      String today = '2026-12-08',
    }) => CloudBackupRules.loginPromptDue(
      signedIn: signedIn,
      shown: shown,
      firstUsedDate: first,
      today: today,
    );

    test('처음 쓴 날을 1일째로 3일째부터 보인다', () {
      expect(due(today: '2026-12-07'), isFalse); // 2일째
      expect(due(today: '2026-12-08'), isTrue); // 3일째
      expect(due(today: '2026-12-20'), isTrue);
    });

    test('로그인했거나 이미 보였거나 처음 쓴 날을 모르면 안 보인다', () {
      expect(due(signedIn: true), isFalse);
      expect(due(shown: true), isFalse);
      expect(due(first: null), isFalse);
    });
  });
}
