/// 도메인 규칙 위반. 화면은 이 예외를 잡아 [message]로 안내한다.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// 사용자에게 보여줄 한국어 문구.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class TodoNotFound extends AppException {
  const TodoNotFound() : super('할일을 찾을 수 없어요.');
}

class AlreadyCompleted extends AppException {
  const AlreadyCompleted() : super('이미 완료한 할일이에요.');
}

class ChecklistIncomplete extends AppException {
  const ChecklistIncomplete() : super('모든 항목을 체크해야 완료할 수 있어요.');
}

class CancelNotAllowed extends AppException {
  const CancelNotAllowed() : super('완료 취소는 완료한 날에만 할 수 있어요.');
}

class InsufficientPoints extends AppException {
  const InsufficientPoints() : super('포인트가 부족해요.');
}

/// 교환소에서 바꾸기에 발자국이 모자람 (PRD 3.25).
class InsufficientFootprints extends AppException {
  const InsufficientFootprints() : super('발자국이 부족해요.');
}

/// 할일 입력에서 문제가 된 칸. 화면이 그 칸에 빨간 테두리와 문구를 보여준다.
enum TodoField { title, category, date, items, weekdays }

/// 할일 입력값이 규칙에 맞지 않음. 문구는 원인별로 넘기고, 칸을 알면 [field]도 넘긴다.
class InvalidTodo extends AppException {
  const InvalidTodo(super.message, {this.field});

  final TodoField? field;
}

class TodoNotDueToday extends AppException {
  const TodoNotDueToday() : super('오늘 할일만 완료할 수 있어요.');
}

class PetNotFound extends AppException {
  const PetNotFound() : super('펫을 찾을 수 없어요.');
}

class UnknownSpecies extends AppException {
  const UnknownSpecies() : super('없는 펫 종류예요.');
}

class PetAlreadyOwned extends AppException {
  const PetAlreadyOwned() : super('이미 함께하고 있는 펫이에요.');
}

class NoFoodInStock extends AppException {
  const NoFoodInStock() : super('가진 먹이가 없어요. 상점에서 사 주세요.');
}

class PetFull extends AppException {
  const PetFull() : super('배가 불러서 더 먹을 수 없어요.');
}

class InvalidPetName extends AppException {
  const InvalidPetName() : super('이름은 1~10자로 지어 주세요.');
}

class FoodNotFound extends AppException {
  const FoodNotFound() : super('없는 먹이예요.');
}

class TodoLocked extends AppException {
  const TodoLocked() : super('완료한 할일은 수정할 수 없어요. 완료를 취소한 뒤 수정해 주세요.');
}

class ItemNotFound extends AppException {
  const ItemNotFound() : super('없는 아이템이에요.');
}

class ItemNotOnSale extends AppException {
  const ItemNotOnSale() : super('지금은 팔지 않는 한정 아이템이에요.');
}

class ItemAlreadyOwned extends AppException {
  const ItemAlreadyOwned() : super('이미 가지고 있는 아이템이에요.');
}

class ItemNotOwned extends AppException {
  const ItemNotOwned() : super('가지고 있지 않은 아이템이에요.');
}

class FreezeFull extends AppException {
  const FreezeFull() : super('프리즈는 2개까지만 가질 수 있어요.');
}

/// 가져오려는 파일이 이 앱이 내보낸 파일이 아니거나 내용이 망가짐 (PRD 3.11).
class InvalidBackupFile extends AppException {
  const InvalidBackupFile() : super('투두펫에서 내보낸 파일이 아니거나 내용이 망가졌어요.');
}

/// 더 새 버전 앱에서 내보낸 파일 (PRD 3.11).
class BackupFromNewerApp extends AppException {
  const BackupFromNewerApp()
    : super('더 새 버전 앱에서 만든 파일이에요. 앱을 업데이트한 뒤 가져와 주세요.');
}

/// 클라우드 백업을 쓸 수 없음 (Firebase 설정이 없거나 준비에 실패, PRD 3.17).
class CloudUnavailable extends AppException {
  const CloudUnavailable() : super('지금은 클라우드 백업을 쓸 수 없어요.');
}

/// 로그인이 필요한 일을 로그인하지 않고 하려 함.
class NotSignedIn extends AppException {
  const NotSignedIn() : super('먼저 로그인해 주세요.');
}

/// 서버에 백업이 없음.
class NoCloudBackup extends AppException {
  const NoCloudBackup() : super('저장된 백업이 없어요.');
}

/// 백업이 서버에 넣을 수 있는 크기를 넘음.
class CloudBackupTooLarge extends AppException {
  const CloudBackupTooLarge()
    : super('기록이 너무 많아 클라우드에 백업할 수 없어요. 데이터 내보내기를 써 주세요.');
}

/// 인터넷 연결이나 서버 문제로 실패.
class CloudRequestFailed extends AppException {
  const CloudRequestFailed() : super('연결이 원활하지 않아요. 잠시 뒤 다시 시도해 주세요.');
}
