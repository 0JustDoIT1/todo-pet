import '../../../core/date/date_key.dart';

/// 계정·클라우드 백업 규칙 (PRD 3.17). 순수 함수만 둔다.
abstract final class CloudBackupRules {
  /// 서버 문서 하나에 넣는 백업(압축한 내용)의 최대 크기. Firestore 문서 한도(1MiB)보다 여유 있게.
  static const maxBytes = 900 * 1024;

  /// 로그인을 권하는 날: 처음 쓴 날을 1일째로 3일째.
  static const loginPromptDay = 3;

  /// 자동 백업을 할 때인지: 로그인했고, 오늘(현지 날짜) 아직 백업하지 않았으면.
  /// 이 기기에서 백업이나 되살리기를 한 번도 하지 않았으면([lastBackupAt]이 비면) 하지 않는다.
  /// 새 기기에서 로그인한 직후나 데이터 초기화 뒤에 서버 백업을 빈 데이터로 덮어쓰지 않게.
  static bool autoBackupDue({
    required bool signedIn,
    required DateTime? lastBackupAt,
    required DateTime now,
  }) {
    if (!signedIn || lastBackupAt == null) return false;
    return dateKey(lastBackupAt.toLocal()) != dateKey(now);
  }

  /// 홈에서 로그인 안내를 보일 때인지: 로그인하지 않았고, 안내를 보인 적 없고, 쓴 지 3일째 이후.
  static bool loginPromptDue({
    required bool signedIn,
    required bool shown,
    required String? firstUsedDate,
    required String today,
  }) {
    if (signedIn || shown || firstUsedDate == null) return false;
    return daysBetween(firstUsedDate, today) >= loginPromptDay - 1;
  }
}
