import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../pet/data/dex_service.dart';
import '../../pet/domain/pet_event_kind.dart';
import '../../pet/domain/pet_rules.dart';
import '../../todo/domain/streak_rules.dart';
import '../../todo/domain/todo_enums.dart';
import '../domain/achievement_rules.dart';
import '../domain/footprint_reason.dart';
import '../domain/mission_rules.dart';
import '../domain/weekly_goal_rules.dart';

/// 이번 주 목표 진행.
class WeekProgress {
  const WeekProgress({
    required this.weekStart,
    required this.target,
    required this.done,
    required this.adjusted,
    required this.achieved,
  });

  final String weekStart;
  final int target;
  final int done;
  final bool adjusted;
  final bool achieved;
}

/// 업적 하나의 상태 (기록 탭).
class AchievementStatus {
  const AchievementStatus({
    required this.def,
    required this.progress,
    required this.achievedAt,
  });

  final AchievementDef def;
  final int progress;
  final DateTime? achievedAt;

  bool get achieved => achievedAt != null;
}

/// 한 번 확인([RewardService.sync])해서 새로 받은 보상.
class RewardResult {
  const RewardResult({
    this.achievements = const [],
    this.missions = const [],
    this.weeklyAchieved = false,
    this.friendLevels = 0,
  });

  final List<AchievementDef> achievements;
  final List<StartMission> missions;

  /// 이번 확인에서 이번 주 목표를 달성했는지(발자국 2 + 특별 먹이 1).
  final bool weeklyAchieved;

  /// 이번에 발자국을 받은 우정 레벨 수.
  final int friendLevels;

  int get footprints =>
      achievements.fold(0, (s, a) => s + a.footprints) +
      missions.length * MissionRules.footprints +
      (weeklyAchieved ? WeeklyGoalRules.footprints : 0) +
      friendLevels;

  bool get isEmpty =>
      achievements.isEmpty &&
      missions.isEmpty &&
      !weeklyAchieved &&
      friendLevels == 0;
}

/// 주간 목표·시작 미션·업적·발자국 (PRD 3.23~3.25).
/// 보상은 기록을 보고 [sync]가 한 번에 판단한다. 같은 이유는 발자국 이력의
/// 이유 키로 한 번만 주므로 여러 번 불러도 된다.
class RewardService {
  RewardService(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  String get _today => dateKey(_now());

  /// 발자국 잔액 = 이력 합계.
  Future<int> balance() async {
    final sum = _db.footprintHistory.amount.sum();
    final row = await (_db.selectOnly(
      _db.footprintHistory,
    )..addColumns([sum])).getSingle();
    return row.read(sum) ?? 0;
  }

  /// 이번 주 목표 행. 없으면 지난 주 기록으로 목표를 정해 만든다.
  Future<WeeklyGoal> ensureWeek() async {
    final week = WeeklyGoalRules.weekStart(_today);
    final existing = await _week(week);
    if (existing != null) return existing;
    final target = WeeklyGoalRules.initialTarget(await _pastWeekCounts(week));
    await _db
        .into(_db.weeklyGoals)
        .insert(
          WeeklyGoalsCompanion.insert(weekStart: week, target: target),
          mode: InsertMode.insertOrIgnore,
        );
    return (await _week(week))!;
  }

  /// 이번 주 진행.
  Future<WeekProgress> weekProgress() async {
    final goal = await ensureWeek();
    return WeekProgress(
      weekStart: goal.weekStart,
      target: goal.target,
      done: await _completedBetween(
        goal.weekStart,
        WeeklyGoalRules.weekEnd(goal.weekStart),
      ),
      adjusted: goal.adjusted,
      achieved: goal.achievedAt != null,
    );
  }

  /// 이번 주 목표를 직접 바꾼다(주에 한 번, 5~35). 이미 바꿨으면 false.
  Future<bool> adjustTarget(int target) => _db.transaction(() async {
    final goal = await ensureWeek();
    if (!WeeklyGoalRules.canAdjust(adjusted: goal.adjusted)) return false;
    await (_db.update(
      _db.weeklyGoals,
    )..where((g) => g.weekStart.equals(goal.weekStart))).write(
      WeeklyGoalsCompanion(
        target: Value(WeeklyGoalRules.clamp(target)),
        adjusted: const Value(true),
      ),
    );
    return true;
  });

  /// 지난 주간 목표 기록 (최근 주 먼저, 이번 주 제외).
  Future<List<WeekProgress>> pastWeeks() async {
    final current = WeeklyGoalRules.weekStart(_today);
    final rows =
        await (_db.select(_db.weeklyGoals)
              ..where((g) => g.weekStart.isSmallerThanValue(current))
              ..orderBy([(g) => OrderingTerm.desc(g.weekStart)]))
            .get();
    return [
      for (final g in rows)
        WeekProgress(
          weekStart: g.weekStart,
          target: g.target,
          done: await _completedBetween(
            g.weekStart,
            WeeklyGoalRules.weekEnd(g.weekStart),
          ),
          adjusted: g.adjusted,
          achieved: g.achievedAt != null,
        ),
    ];
  }

  /// 달성한 시작 미션 키.
  Future<Set<String>> doneMissionKeys() async => {
    for (final a in await (_db.select(
      _db.achievements,
    )..where((a) => a.id.like('mission:%'))).get())
      a.id,
  };

  /// 모든 업적의 진행·달성 상태 (기록 탭).
  Future<List<AchievementStatus>> achievementStatuses() async {
    final stats = await _achievementStats();
    final achieved = {
      for (final a in await _db.select(_db.achievements).get())
        a.id: a.achievedAt,
    };
    return [
      for (final def in AchievementRules.all)
        AchievementStatus(
          def: def,
          progress: AchievementRules.progress(def, stats),
          achievedAt: achieved[def.key],
        ),
    ];
  }

  /// 고른 칭호(업적 키). 없으면 null.
  Future<String?> titleKey() async =>
      (await _db.select(_db.userProfile).getSingle()).titleId;

  /// 칭호를 고른다. [key]가 null이면 칭호 없음. 달성하지 않은 업적은 고를 수 없다.
  Future<void> setTitle(String? key) async {
    if (key != null) {
      final row = await (_db.select(
        _db.achievements,
      )..where((a) => a.id.equals(key))).getSingleOrNull();
      if (row == null || AchievementRules.byKey(key) == null) return;
    }
    await _db
        .update(_db.userProfile)
        .write(UserProfileCompanion(titleId: Value(key)));
  }

  /// 기록을 보고 새 보상을 모두 준다: 주간 목표 → 시작 미션 → 업적 → 우정 레벨.
  Future<RewardResult> sync() => _db.transaction(() async {
    final today = _today;
    final now = _now();

    // 주간 목표
    var weeklyAchieved = false;
    final goal = await ensureWeek();
    if (goal.achievedAt == null) {
      final done = await _completedBetween(
        goal.weekStart,
        WeeklyGoalRules.weekEnd(goal.weekStart),
      );
      if (done >= goal.target) {
        await (_db.update(_db.weeklyGoals)
              ..where((g) => g.weekStart.equals(goal.weekStart)))
            .write(WeeklyGoalsCompanion(achievedAt: Value(now)));
        weeklyAchieved = await _grant(
          WeeklyGoalRules.footprints,
          FootprintReason.weekly,
          'weekly:${goal.weekStart}',
        );
        if (weeklyAchieved) await _addFood('special');
      }
    }

    final achievedKeys = {
      for (final a in await _db.select(_db.achievements).get()) a.id,
    };

    // 시작 미션
    final missions = <StartMission>[];
    for (final m in MissionRules.newlyDone(
      await _missionStats(),
      achievedKeys,
    )) {
      await _markAchieved(m.key, now);
      if (await _grant(
        MissionRules.footprints,
        FootprintReason.mission,
        m.key,
      )) {
        missions.add(m);
      }
    }

    // 업적
    final achievements = <AchievementDef>[];
    for (final a in AchievementRules.newlyReached(
      await _achievementStats(),
      achievedKeys,
    )) {
      await _markAchieved(a.key, now);
      if (await _grant(a.footprints, FootprintReason.achievement, a.key)) {
        achievements.add(a);
      }
    }

    // 우정 레벨 (펫 이벤트에 남은 레벨마다 한 번)
    var friendLevels = 0;
    final levels = await (_db.select(
      _db.petEvents,
    )..where((e) => e.kind.equalsValue(PetEventKind.friendLevel))).get();
    for (final e in levels) {
      if (await _grant(
        1,
        FootprintReason.friendLevel,
        'friend:${e.petId}:${e.value}',
        date: today,
      )) {
        friendLevels++;
      }
    }

    return RewardResult(
      achievements: achievements,
      missions: missions,
      weeklyAchieved: weeklyAchieved,
      friendLevels: friendLevels,
    );
  });

  // ---------- 내부 ----------

  Future<WeeklyGoal?> _week(String weekStart) => (_db.select(
    _db.weeklyGoals,
  )..where((g) => g.weekStart.equals(weekStart))).getSingleOrNull();

  /// 이번 주 전 최대 4주의 완료 수(최근 주 먼저). 처음 쓴 날보다 앞선 주는 뺀다.
  Future<List<int>> _pastWeekCounts(String currentWeek) async {
    final profile = await _db.select(_db.userProfile).getSingle();
    final first = profile.firstUsedDate;
    if (first == null) return const [];
    final counts = <int>[];
    for (var i = 1; i <= WeeklyGoalRules.lookbackWeeks; i++) {
      final start = addDays(currentWeek, -7 * i);
      final end = WeeklyGoalRules.weekEnd(start);
      if (end.compareTo(first) < 0) break;
      counts.add(await _completedBetween(start, end));
    }
    return counts;
  }

  /// [from]~[to] 날짜(포함)에 완료한 회차 수.
  Future<int> _completedBetween(String from, String to) async {
    final count = _db.todoOccurrences.id.count();
    final row =
        await (_db.selectOnly(_db.todoOccurrences)
              ..addColumns([count])
              ..where(
                _db.todoOccurrences.status.equalsValue(
                      OccurrenceStatus.completed,
                    ) &
                    _db.todoOccurrences.date.isBetweenValues(from, to),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  /// 발자국을 준다. 같은 이유 키가 이미 있으면 주지 않고 false.
  Future<bool> _grant(
    int amount,
    FootprintReason reason,
    String refKey, {
    String? date,
  }) async {
    final exists = await (_db.select(
      _db.footprintHistory,
    )..where((f) => f.refKey.equals(refKey))).getSingleOrNull();
    if (exists != null) return false;
    await _db
        .into(_db.footprintHistory)
        .insert(
          FootprintHistoryCompanion.insert(
            amount: amount,
            reason: reason,
            refKey: refKey,
            date: date ?? _today,
            createdAt: _now(),
          ),
        );
    return true;
  }

  Future<void> _markAchieved(String key, DateTime at) => _db
      .into(_db.achievements)
      .insert(
        AchievementsCompanion.insert(id: key, achievedAt: at),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> _addFood(String foodId) async {
    final row = await (_db.select(
      _db.foodStock,
    )..where((f) => f.foodId.equals(foodId))).getSingleOrNull();
    await _db
        .into(_db.foodStock)
        .insertOnConflictUpdate(
          FoodStockCompanion.insert(
            foodId: foodId,
            count: (row?.count ?? 0) + 1,
          ),
        );
  }

  Future<List<TodoOccurrence>> _completed() => (_db.select(
    _db.todoOccurrences,
  )..where((o) => o.status.equalsValue(OccurrenceStatus.completed))).get();

  Future<int> _attendanceStreak() async {
    final rows = await (_db.select(_db.todoOccurrences).join([
      innerJoin(_db.todos, _db.todos.id.equalsExp(_db.todoOccurrences.todoId)),
    ])..where(_db.todos.type.equalsValue(TodoType.repeat))).get();
    return StreakRules.attendanceStreak(
      [
        for (final r in rows)
          (
            date: r.readTable(_db.todoOccurrences).date,
            status: r.readTable(_db.todoOccurrences).status,
          ),
      ],
      today: _today,
      frozenDates: {
        for (final f in await _db.select(_db.streakFreezes).get()) f.date,
      },
    );
  }

  Future<MissionStats> _missionStats() async {
    final todos = await _db.select(_db.todos).get();
    final profile = await _db.select(_db.userProfile).getSingle();
    final placed = await (_db.select(
      _db.ownedItems,
    )..where((i) => i.placedX.isNotNull())).get();
    final fed =
        await (_db.select(_db.petEvents)
              ..where((e) => e.kind.equalsValue(PetEventKind.fed))
              ..limit(1))
            .get();
    return MissionStats(
      todosCreated: todos.length,
      totalCompleted: (await _completed()).length,
      fed: fed.isNotEmpty,
      decorated: profile.equippedBackgroundId != null || placed.isNotEmpty,
      habitCreated: todos.any((t) => t.type == TodoType.repeat),
      attendanceStreak: await _attendanceStreak(),
    );
  }

  Future<AchievementStats> _achievementStats() async {
    final completed = await _completed();
    final categoryOf = {
      for (final t in await _db.select(_db.todos).get()) t.id: t.categoryId,
    };
    final byCategory = <String, int>{};
    for (final o in completed) {
      final c = categoryOf[o.todoId];
      if (c != null) byCategory[c] = (byCategory[c] ?? 0) + 1;
    }
    final achievedWeeks = {
      for (final g in await (_db.select(
        _db.weeklyGoals,
      )..where((g) => g.achievedAt.isNotNull())).get())
        g.weekStart,
    };
    final pets = await _db.select(_db.pets).get();
    return AchievementStats(
      totalCompleted: completed.length,
      attendanceStreak: await _attendanceStreak(),
      categoryCompleted: byCategory,
      weeklyStreak: WeeklyGoalRules.achievedStreak(
        achievedWeeks,
        WeeklyGoalRules.weekStart(_today),
      ),
      bondedPets: pets.where((p) => p.exp >= PetRules.bestieAffection).length,
      dexPercent: await DexService(_db, _now).percent(),
    );
  }
}

final rewardServiceProvider = Provider<RewardService>(
  (ref) =>
      RewardService(ref.watch(appDatabaseProvider), ref.watch(nowProvider)),
);
