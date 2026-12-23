import 'package:drift/drift.dart';

import '../../features/pet/domain/pet_event_kind.dart';
import '../../features/points/domain/point_reason.dart';
import '../../features/rewards/domain/footprint_reason.dart';
import '../../features/settings/domain/display_settings.dart';
import '../../features/shop/domain/shop_items.dart';
import '../../features/todo/domain/todo_enums.dart';

// 날짜 컬럼(*Date)은 현지 기준 'yyyy-MM-dd' 문자열이다 (PRD 5장: 일일 기준은 현지 자정).
// 종·먹이·카테고리는 코드 상수라 문자열 id만 저장한다 (PRD 6장).

@TableIndex(name: 'todos_date', columns: {#date})
class Todos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => textEnum<TodoType>()();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get difficulty => textEnum<Difficulty>()();
  TextColumn get categoryId => text().nullable()();

  /// 원타임·체크리스트의 현재 날짜. 이월하면 바뀐다.
  TextColumn get date => text().nullable()();

  /// 처음 정한 날짜. "N일 지연" 표시에 쓴다.
  TextColumn get originalDate => text().nullable()();

  /// 반복 요일 비트마스크 (월=1, 화=2, … 일=64). 매일은 127.
  IntColumn get repeatWeekdays => integer().nullable()();

  /// 알림 시각 (하루 중 몇 분째, 0~1439). 비면 시각 없음 (v10, PRD 3.1).
  IntColumn get timeMinute => integer().nullable()();

  /// 만든 날. 반복 할일은 이 날부터 결석을 기록한다.
  TextColumn get startDate => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// 삭제는 표시만 한다(지난 기록과 포인트 보존).
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

class ChecklistItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get todoId => integer().references(Todos, #id)();
  TextColumn get title => text().withLength(min: 1)();
  BoolColumn get checked => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer()();
}

/// 할일 회차(할일 + 날짜). 포인트 중복 지급 방지 기준.
@TableIndex(name: 'todo_occurrences_date', columns: {#date})
class TodoOccurrences extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get todoId => integer().references(Todos, #id)();
  TextColumn get date => text()();
  TextColumn get status => textEnum<OccurrenceStatus>()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {todoId, date},
  ];
}

/// 포인트 이력. 추가만 하고 수정·삭제하지 않는다. 잔액은 amount 합계.
@TableIndex(name: 'point_history_date', columns: {#date})
class PointHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();
  TextColumn get reason => textEnum<PointReason>()();
  TextColumn get date => text()();
  IntColumn get occurrenceId =>
      integer().nullable().references(TodoOccurrences, #id)();

  /// 먹이 id 또는 입양한 종 id.
  TextColumn get itemId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// 결제 번호 (v16, PRD 3.20). 산 포인트만 있다. 같은 번호는 한 번만 지급한다
  /// (지급할 때 트랜잭션 안에서 확인. SQLite는 칸을 추가하며 UNIQUE를 걸 수 없다).
  TextColumn get purchaseId => text().nullable()();
}

class Pets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get speciesId => text().unique()();
  TextColumn get name => text().withLength(min: 1, max: 10)();
  IntColumn get stage => integer().withDefault(const Constant(1))();
  IntColumn get exp => integer().withDefault(const Constant(0))();
  IntColumn get mood => integer()();
  IntColumn get hunger => integer()();
  DateTimeColumn get lastUpdatedAt => dateTime()();
  IntColumn get tapCount => integer().withDefault(const Constant(0))();
  TextColumn get tapDate => text().nullable()();

  /// 마지막으로 탭 보상(기분·애정도)을 받은 시각 (v4). 1시간 쿨타임 기준.
  DateTimeColumn get lastTapGainAt => dateTime().nullable()();

  // 취향 (v7, PRD 3.12). 비어 있으면 처음 읽을 때 무작위로 정한다.
  /// 좋아하는 먹이 등급 id (basic·snack·special).
  TextColumn get favoriteFoodId => text().nullable()();

  /// 좋아하는 배경 id (기본 방 포함).
  TextColumn get favoriteBackgroundId => text().nullable()();

  /// 좋아하는 먹이·배경을 사용자가 알게 됐는지.
  BoolColumn get favoriteFoodKnown =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get favoriteBackgroundKnown =>
      boolean().withDefault(const Constant(false))();

  /// 입은 색상 id (v9, PRD 3.8). 비어 있으면 기본색.
  TextColumn get skinId => text().nullable()();

  /// 성격 id (v13, PRD 3.18): active·calm·shy. 비어 있으면 처음 읽을 때 무작위로 정한다.
  TextColumn get personality => text().nullable()();

  /// 좋아하는 할일 카테고리 id (v15, PRD 3.12). 비어 있으면 처음 읽을 때 무작위로 정한다.
  TextColumn get favoriteCategoryId => text().nullable()();

  /// 좋아하는 할일 카테고리를 알게 됐는지 (v15).
  BoolColumn get favoriteCategoryKnown =>
      boolean().withDefault(const Constant(false))();

  // 하루 애정도 상한 (v17, PRD 3.3). [affectionDate]가 오늘이 아니면 두 합계는 0으로 본다.
  /// 아래 두 합계의 날짜 (현지 'yyyy-MM-dd').
  TextColumn get affectionDate => text().nullable()();

  /// 그날 먹이로 오른 애정도 합계 (하루 최대 +20).
  IntColumn get foodAffectionToday =>
      integer().withDefault(const Constant(0))();

  /// 그날 할 일 완료로 오른 애정도 합계 (하루 최대 +10).
  IntColumn get todoAffectionToday =>
      integer().withDefault(const Constant(0))();

  /// 생활 시간대 id (v17, PRD 3.26). 비어 있으면 계열 처음 시간대.
  TextColumn get lifeTime => text().nullable()();

  /// 생활 시간대가 마지막으로 바뀐 날 (현지 'yyyy-MM-dd'). 바뀐 적 없으면 비어 있음.
  TextColumn get lifeTimeChangedOn => text().nullable()();

  /// 입은 액세서리 id (v20). 2026-12-23 액세서리를 빼서 더 쓰지 않는다(데이터가 사라지지
  /// 않게 칸은 남김, 산 것은 돌려줌).
  TextColumn get accessoryId => text().nullable()();

  /// 고른 내 펫 카드 테두리 id (v20, PRD 3.25). 비어 있으면 기본(우정 Lv2부터 금빛).
  TextColumn get cardFrameId => text().nullable()();

  /// 펫 꾸밈 (v21, PRD 3.27): 걸음 자국·주변 반짝임·생각 풍선 id. 비어 있으면 없음(풍선은 기본).
  TextColumn get trailId => text().nullable()();
  TextColumn get auraId => text().nullable()();
  TextColumn get bubbleId => text().nullable()();

  /// 전용 자리로 고른 소품 id (v21). 졸릴 때 이 소품 위에서 잔다. 비어 있으면 없음.
  TextColumn get bedPropId => text().nullable()();
}

/// 펫 이벤트 (v8, PRD 3.13). 일기장에 쓴다. 추가만 하고 수정·삭제하지 않는다.
@TableIndex(name: 'pet_events_pet', columns: {#petId})
class PetEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get petId => integer().references(Pets, #id)();
  TextColumn get kind => textEnum<PetEventKind>()();

  /// 종류마다 다름: 단계, 먹이 등급 id, 배경 id. 입양은 비어 있음.
  TextColumn get value => text().nullable()();

  /// 현지 'yyyy-MM-dd'.
  TextColumn get date => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// 항상 1행(id = 1).
class UserProfile extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get activePetId => integer().nullable().references(Pets, #id)();
  TextColumn get lastProcessedDate => text().nullable()();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();

  /// 장착한 배경 id (v2). 비어 있으면 기본 방.
  TextColumn get equippedBackgroundId => text().nullable()();

  /// 글씨 크기 (v5, PRD 3.11). 기본은 보통(휴대폰 글씨 크기 그대로).
  TextColumn get textSize => textEnum<TextSizeSetting>().withDefault(
    Constant(TextSizeSetting.normal.name),
  )();

  /// 화면 테마 (v5, PRD 3.11). 기본은 휴대폰 설정 따름.
  TextColumn get themeMode => textEnum<ThemeSetting>().withDefault(
    Constant(ThemeSetting.system.name),
  )();

  // 알림 설정 (v6, PRD 3.9). 종류별 켜짐과 시각(자정부터 지난 분). 기본은 모두 켜짐.
  // notifyMorning은 할 일 시각 알림 켜짐으로 쓴다(2026-12-08), notifyMorningMinute은 쓰지 않는다.
  // notifyEvening은 남은 할 일 알림이다.
  BoolColumn get notifyMorning => boolean().withDefault(const Constant(true))();
  IntColumn get notifyMorningMinute =>
      integer().withDefault(const Constant(8 * 60))();
  BoolColumn get notifyEvening => boolean().withDefault(const Constant(true))();
  IntColumn get notifyEveningMinute =>
      integer().withDefault(const Constant(21 * 60))();
  BoolColumn get notifyHabit => boolean().withDefault(const Constant(true))();
  IntColumn get notifyHabitMinute =>
      integer().withDefault(const Constant(20 * 60))();

  /// 알림 권한을 한 번 물었는지 (v6). 첫 완료 보상 안내 직후 1회만 묻는다.
  BoolColumn get notificationAsked =>
      boolean().withDefault(const Constant(false))();

  /// 처음 쓴 날 'yyyy-MM-dd' (v11, PRD 3.17). 비어 있으면 앱을 열 때 오늘로 채운다.
  /// 쓴 지 3일째 로그인 안내의 기준.
  TextColumn get firstUsedDate => text().nullable()();

  /// 마지막으로 클라우드에 백업한 시각 (v11). 자동 백업을 하루 한 번만 하는 기준.
  DateTimeColumn get cloudBackupAt => dateTime().nullable()();

  /// 3일째 로그인 안내를 보였는지 (v11). 한 번 보이면 다시 띄우지 않는다.
  BoolColumn get loginPromptShown =>
      boolean().withDefault(const Constant(false))();

  /// 잠금화면 꾸미기 켜짐 (v14, PRD 3.19). 켜 두면 방 배경·펫이 바뀔 때 잠금화면 배경을 다시 만든다.
  BoolColumn get lockWallpaper =>
      boolean().withDefault(const Constant(false))();

  /// 펫 알림 켜짐 (v15, PRD 3.9): 배고파질 때·3일 동안 안 열었을 때.
  BoolColumn get notifyPet => boolean().withDefault(const Constant(true))();

  /// 광고 제거를 샀는지 (v16, PRD 3.20). 스토어 기록으로 되살릴 수 있다.
  BoolColumn get adsRemoved => boolean().withDefault(const Constant(false))();

  /// 고른 칭호(업적 id) (v18, PRD 3.24). 비어 있으면 칭호 없음.
  TextColumn get titleId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 보유한 배경·소품 (v2, PRD 3.8). 같은 아이템은 한 번만 산다.
class OwnedItems extends Table {
  TextColumn get itemId => text()();
  TextColumn get kind => textEnum<ItemKind>()();
  DateTimeColumn get acquiredAt => dateTime()();

  /// 소품을 놓은 위치(맵 크기에 대한 비율 0~1). 놓지 않았으면 비어 있다.
  RealColumn get placedX => real().nullable()();
  RealColumn get placedY => real().nullable()();

  @override
  Set<Column> get primaryKey => {itemId};
}

/// 프리즈를 쓴 날 (v3, PRD 3.6). 그날은 출석 스트릭이 이어진 것으로 본다.
class StreakFreezes extends Table {
  TextColumn get date => text()();
  DateTimeColumn get usedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {date};
}

/// 가진 먹이 (v12, PRD 3.5). 상점에서 사면 등급별 개수가 늘고, 홈 돌보기에서 주면 준다.
/// 개수가 0이 되면 행을 지운다.
class FoodStock extends Table {
  /// 먹이 등급 id (basic·snack·special, lib/features/pet/domain/foods.dart)
  TextColumn get foodId => text()();
  IntColumn get count => integer()();

  @override
  Set<Column> get primaryKey => {foodId};
}

/// 발자국 이력 (v18, PRD 3.25). 잔액은 합계. 추가만 한다.
class FootprintHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();
  TextColumn get reason => textEnum<FootprintReason>()();

  /// 같은 이유로 두 번 주지 않게 하는 키(weekly:주 시작일, mission:id, ach:id,
  /// friend:펫id:Lv, exchange:아이템 id).
  TextColumn get refKey => text().unique()();

  /// 현지 'yyyy-MM-dd'.
  TextColumn get date => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// 주간 목표 (v18, PRD 3.23). 주마다 1행. 완료 수는 회차에서 센다.
class WeeklyGoals extends Table {
  /// 그 주 월요일 'yyyy-MM-dd'.
  TextColumn get weekStart => text()();
  IntColumn get target => integer()();

  /// 그 주에 직접 바꿨는지(한 번만 바꿀 수 있다).
  BoolColumn get adjusted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get achievedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {weekStart};
}

/// 달성한 업적·시작 미션 (v18, PRD 3.24). 한 번 달성하면 지우지 않는다.
class Achievements extends Table {
  /// `ach:업적 id` 또는 `mission:미션 id`.
  TextColumn get id => text()();
  DateTimeColumn get achievedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 도감에서 본 것 (v19, PRD 3.26). 지금은 모션만 남긴다. 한 번 보면 지우지 않는다.
class DexSeen extends Table {
  TextColumn get speciesId => text()();

  /// 종류. 'move'(모션).
  TextColumn get kind => text()();

  /// 종류마다 다름. 모션은 PetMove 이름.
  TextColumn get value => text()();
  DateTimeColumn get seenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {speciesId, kind, value};
}
