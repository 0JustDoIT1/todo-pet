import '../../todo/domain/categories.dart';

/// 업적 묶음 (PRD 3.24). 기록 탭에서 이 순서로 보여준다.
enum AchievementGroup {
  completed('누적 완료'),
  streak('출석 스트릭'),
  category('카테고리'),
  weekly('주간 목표'),
  bond('단짝'),
  dex('도감');

  const AchievementGroup(this.label);
  final String label;
}

/// 업적 하나. [id]는 DB에 `ach:` + id로 남는다(바꾸지 않는다).
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.group,
    required this.goal,
    required this.footprints,
    required this.title,
    required this.label,
    this.categoryId,
  });

  final String id;
  final AchievementGroup group;

  /// 달성 기준 수.
  final int goal;
  final int footprints;

  /// 달성하면 받는 칭호.
  final String title;

  /// 조건 설명 (예: '할 일 100개 완료').
  final String label;

  /// 카테고리 업적만 있다.
  final String? categoryId;

  String get key => 'ach:$id';
}

/// 업적 진행에 쓰는 기록.
class AchievementStats {
  const AchievementStats({
    required this.totalCompleted,
    required this.attendanceStreak,
    required this.categoryCompleted,
    required this.weeklyStreak,
    required this.bondedPets,
    this.dexPercent = 0,
  });

  final int totalCompleted;
  final int attendanceStreak;

  /// 카테고리 id → 완료 수.
  final Map<String, int> categoryCompleted;

  /// 주간 목표 연속 달성 주 수.
  final int weeklyStreak;

  /// 애정도 500(단짝) 이상인 펫 수.
  final int bondedPets;

  /// 도감 채운 비율 (0~100, Phase 5-3).
  final int dexPercent;
}

/// 업적 목록·보상·칭호 (docs/decisions.md '업적·발자국'). 수치는 초기값.
abstract final class AchievementRules {
  static const _categoryTitles = {
    'work': '열일러',
    'health': '운동왕',
    'housework': '살림꾼',
    'growth': '성장러',
    'social': '약속지킴이',
    'admin': '서류 달인',
    'leisure': '쉼 전문가',
    'etc': '만능',
  };

  /// 카테고리 업적 기준.
  static const categoryGoal = 50;

  static final List<AchievementDef> all = [
    for (final (goal, fp, title) in const [
      (10, 1, '첫걸음'),
      (50, 1, '꾸준이'),
      (100, 2, '백 번의 약속'),
      (300, 3, '해내는 사람'),
      (500, 4, '오백 장인'),
      (1000, 5, '천 번의 발자국'),
    ])
      AchievementDef(
        id: 'done_$goal',
        group: AchievementGroup.completed,
        goal: goal,
        footprints: fp,
        title: title,
        label: '할 일 $goal개 완료',
      ),
    for (final (goal, fp, title) in const [
      (7, 1, '일주일 친구'),
      (30, 2, '한 달 지기'),
      (100, 3, '백일 단짝'),
      (365, 5, '일 년 동행'),
    ])
      AchievementDef(
        id: 'streak_$goal',
        group: AchievementGroup.streak,
        goal: goal,
        footprints: fp,
        title: title,
        label: '출석 $goal일 연속',
      ),
    for (final c in todoCategories)
      AchievementDef(
        id: 'cat_${c.id}',
        group: AchievementGroup.category,
        goal: categoryGoal,
        footprints: 2,
        title: _categoryTitles[c.id]!,
        label: '${c.name} 할 일 $categoryGoal개 완료',
        categoryId: c.id,
      ),
    for (final (goal, fp, title) in const [
      (4, 2, '한 달 개근'),
      (12, 3, '계절 개근'),
      (52, 5, '일 년 개근'),
    ])
      AchievementDef(
        id: 'weekly_$goal',
        group: AchievementGroup.weekly,
        goal: goal,
        footprints: fp,
        title: title,
        label: '주간 목표 $goal주 연속 달성',
      ),
    for (final (goal, fp, title) in const [
      (1, 1, '첫 단짝'),
      (3, 3, '단짝 부자'),
      (9, 5, '모두의 친구'),
    ])
      AchievementDef(
        id: 'bond_$goal',
        group: AchievementGroup.bond,
        goal: goal,
        footprints: fp,
        title: title,
        label: '단짝 펫 $goal마리',
      ),
    for (final (goal, fp, title) in const [
      (50, 3, '도감 수집가'),
      (100, 5, '도감 완성'),
    ])
      AchievementDef(
        id: 'dex_$goal',
        group: AchievementGroup.dex,
        goal: goal,
        footprints: fp,
        title: title,
        label: '도감 $goal% 채우기',
      ),
  ];

  /// 업적 키(`ach:…`)로 찾는다.
  static AchievementDef? byKey(String key) {
    for (final a in all) {
      if (a.key == key) return a;
    }
    return null;
  }

  /// 지금 진행 수치.
  static int progress(AchievementDef a, AchievementStats s) =>
      switch (a.group) {
        AchievementGroup.completed => s.totalCompleted,
        AchievementGroup.streak => s.attendanceStreak,
        AchievementGroup.category => s.categoryCompleted[a.categoryId] ?? 0,
        AchievementGroup.weekly => s.weeklyStreak,
        AchievementGroup.bond => s.bondedPets,
        AchievementGroup.dex => s.dexPercent,
      };

  /// 아직 달성하지 않았고 이번에 기준을 넘은 업적.
  static List<AchievementDef> newlyReached(
    AchievementStats stats,
    Set<String> achievedKeys,
  ) => [
    for (final a in all)
      if (!achievedKeys.contains(a.key) && progress(a, stats) >= a.goal) a,
  ];
}
