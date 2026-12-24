import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../points/domain/point_reason.dart';
import '../../shop/domain/shop_items.dart';
import '../../todo/domain/categories.dart';
import '../../todo/domain/streak_rules.dart';
import '../../todo/domain/todo_enums.dart';
import '../domain/diary_rules.dart';
import '../domain/foods.dart';
import '../domain/life_time_rules.dart';
import '../domain/pet_event_kind.dart';

/// 펫 일기장 (PRD 3.13). 저장하지 않고 열 때마다 기록으로 만든다.
/// 입양·성장·취향 발견·먹이는 펫 이벤트, 완료 수와 출석 스트릭은 회차 기록에서 가져온다.
class DiaryService {
  DiaryService(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  /// [petId] 펫의 일기. 함께하기 시작한 날부터 오늘까지, 최근 날짜부터.
  Future<List<DiaryDay>> forPet(int petId) async {
    final pet = await (_db.select(
      _db.pets,
    )..where((p) => p.id.equals(petId))).getSingle();
    final events =
        await (_db.select(_db.petEvents)
              ..where((e) => e.petId.equals(petId))
              ..orderBy([(e) => OrderingTerm(expression: e.createdAt)]))
            .get();
    final today = dateKey(_now());
    final start = await _startDate(pet, events);
    bool inRange(String date) =>
        (start == null || date.compareTo(start) >= 0) &&
        date.compareTo(today) <= 0;

    // 날짜별 완료 수, 반복 할일 완료가 있는 날
    final rows = await (_db.select(_db.todoOccurrences).join([
      innerJoin(_db.todos, _db.todos.id.equalsExp(_db.todoOccurrences.todoId)),
    ])).get();
    final completed = <String, int>{};
    final completedHours = <String, List<int>>{};
    final habitRecords = <DayRecord>[];
    final habitDoneDates = <String>{};
    for (final r in rows) {
      final o = r.readTable(_db.todoOccurrences);
      final isHabit = r.readTable(_db.todos).type == TodoType.repeat;
      if (isHabit) habitRecords.add((date: o.date, status: o.status));
      if (o.status != OccurrenceStatus.completed || !inRange(o.date)) continue;
      completed[o.date] = (completed[o.date] ?? 0) + 1;
      if (o.completedAt case final at?) {
        (completedHours[o.date] ??= []).add(at.hour);
      }
      if (isHabit) habitDoneDates.add(o.date);
    }
    final frozen = {
      for (final f in await _db.select(_db.streakFreezes).get()) f.date,
    };

    final byDate = <String, List<PetEvent>>{};
    for (final e in events) {
      // 축하 이벤트는 하루 한 번 표시용이라 일기에 쓰지 않는다
      if (e.kind == PetEventKind.celebrated) continue;
      if (inRange(e.date)) (byDate[e.date] ??= []).add(e);
    }

    final dates = {...completed.keys, ...byDate.keys};
    return DiaryRules.days([
      for (final date in dates)
        _input(
          date: date,
          events: byDate[date] ?? const [],
          completed: completed[date] ?? 0,
          lifeTimeCount: _countIn(
            completedHours[date] ?? const [],
            _lifeTimeOn(date, events, pet),
          ),
          lifeTime: _lifeTimeOn(date, events, pet),
          streak: habitDoneDates.contains(date)
              ? StreakRules.attendanceStreak(
                  habitRecords,
                  today: date,
                  frozenDates: frozen,
                )
              : null,
          stage: _stageOn(date, events, pet.stage),
        ),
    ]);
  }

  DiaryDayInput _input({
    required String date,
    required List<PetEvent> events,
    required int completed,
    required int lifeTimeCount,
    required LifeTime lifeTime,
    required int? streak,
    required int stage,
  }) {
    Iterable<PetEvent> of(PetEventKind kind) =>
        events.where((e) => e.kind == kind);
    String? foodName(String? id) =>
        id == null ? null : foodById(id)?.nameFor(stage);

    int? highest(PetEventKind kind) => of(kind)
        .map((e) => int.tryParse(e.value ?? ''))
        .nonNulls
        .fold<int?>(null, (a, b) => a == null || b > a ? b : a);
    final fed = [
      for (final e in of(PetEventKind.fed)) ?foodById(e.value ?? ''),
    ];
    // 가장 좋은 먹이 = 먹이 목록에서 뒤쪽(비싼) 등급
    fed.sort((a, b) => foods.indexOf(b).compareTo(foods.indexOf(a)));
    final room = of(PetEventKind.foundBackground).firstOrNull?.value;
    final category = categoryById(
      of(PetEventKind.foundCategory).firstOrNull?.value,
    );
    final rhythm = LifeTime.byId(
      of(PetEventKind.lifeTimeChanged).lastOrNull?.value,
    );

    return DiaryDayInput(
      date: date,
      adopted: of(PetEventKind.adopted).isNotEmpty,
      grewTo: highest(PetEventKind.grew),
      bondTo: highest(PetEventKind.bonded),
      friendLevelTo: highest(PetEventKind.friendLevel),
      foundFoodName: foodName(of(PetEventKind.foundFood).firstOrNull?.value),
      foundRoomName: room == null ? null : backgroundName(room),
      foundCategoryName: category?.name,
      rhythmTypeName: rhythm == null ? null : RhythmRules.typeLabel(rhythm),
      lifeTimeName: lifeTimeCount >= DiaryRules.lifeTimeLineCount
          ? lifeTime.label
          : null,
      attendanceStreak: streak,
      completed: completed,
      bestFoodName: fed.isEmpty ? null : fed.first.nameFor(stage),
      fedCount: fed.length,
      roomThemeId: of(PetEventKind.roomTheme).firstOrNull?.value,
    );
  }

  /// [date] 그날 펫의 생활 시간대: 그날까지 마지막으로 바뀐 시간대, 없으면 계열 처음 시간대.
  LifeTime _lifeTimeOn(String date, List<PetEvent> events, Pet pet) {
    LifeTime? last;
    for (final e in events) {
      if (e.kind != PetEventKind.lifeTimeChanged) continue;
      if (e.date.compareTo(date) > 0) break;
      last = LifeTime.byId(e.value) ?? last;
    }
    return last ?? LifeTimeRules.speciesDefault(pet.speciesId);
  }

  int _countIn(List<int> hours, LifeTime t) =>
      hours.where((h) => LifeTimeRules.at(h) == t).length;

  /// 함께하기 시작한 날: 입양 이벤트 날짜. v8 전에 들어온 펫은 상점 입양 기록 날짜,
  /// 그것도 없으면(온보딩 펫) 처음부터.
  Future<String?> _startDate(Pet pet, List<PetEvent> events) async {
    for (final e in events) {
      if (e.kind == PetEventKind.adopted) return e.date;
    }
    final adoption =
        await (_db.select(_db.pointHistory)
              ..where(
                (h) =>
                    h.reason.equalsValue(PointReason.adoption) &
                    h.itemId.equals(pet.speciesId),
              )
              ..orderBy([(h) => OrderingTerm.desc(h.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return adoption?.date;
  }

  /// [date]에 펫이 몇 단계였는지 (먹이 메뉴 이름용). 그날까지 마지막 성장 이벤트,
  /// 없으면 그 뒤 첫 성장 이벤트의 한 단계 아래, 성장 이벤트가 없으면 지금 단계.
  static int _stageOn(String date, List<PetEvent> events, int current) {
    int? before;
    int? after;
    for (final e in events) {
      if (e.kind != PetEventKind.grew) continue;
      final s = int.tryParse(e.value ?? '');
      if (s == null) continue;
      if (e.date.compareTo(date) <= 0) {
        before = s;
      } else {
        after ??= s - 1;
      }
    }
    return before ?? after ?? current;
  }
}

final diaryServiceProvider = Provider<DiaryService>(
  (ref) => DiaryService(ref.watch(appDatabaseProvider), ref.watch(nowProvider)),
);
