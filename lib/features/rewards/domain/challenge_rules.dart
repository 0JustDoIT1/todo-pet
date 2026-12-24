import 'dart:math';

import '../../../core/date/date_key.dart';
import '../../pet/domain/life_time_rules.dart';
import '../../todo/domain/categories.dart';
import '../../todo/domain/todo_enums.dart';

/// 주간 도전 종류 (PRD 3.29). 이름은 이유 키(`challenge:주:종류`)에 남으므로 바꾸지 않는다.
enum ChallengeKind {
  /// 카테고리 X 할 일 3번
  category,

  /// 습관(반복 할 일) 5번 완료
  habit,

  /// 하루에 3개 이상 끝낸 날 2일
  busyDays,

  /// 체크리스트 1개 끝내기
  checklist,

  /// '상' 난이도 할 일 2개
  hard,

  /// 함께하는 펫의 생활 시간대에 할 일 3개
  lifeTime,

  /// 5일 동안 날마다 1개 이상
  everyDay,

  /// 주말에 할 일 2개
  weekend,
}

/// 이번 주 도전 하나.
class WeeklyChallenge {
  const WeeklyChallenge(this.kind, {this.categoryId});

  final ChallengeKind kind;

  /// [ChallengeKind.category]만 있다.
  final String? categoryId;

  /// 채워야 하는 수.
  int get goal => switch (kind) {
    ChallengeKind.category => 3,
    ChallengeKind.habit => 5,
    ChallengeKind.busyDays => 2,
    ChallengeKind.checklist => 1,
    ChallengeKind.hard => 2,
    ChallengeKind.lifeTime => 3,
    ChallengeKind.everyDay => 5,
    ChallengeKind.weekend => 2,
  };

  /// 기록 탭에 보이는 문장. [lifeTime]은 함께하는 펫의 시간대.
  String label({LifeTime? lifeTime}) => switch (kind) {
    ChallengeKind.category =>
      '${categoryById(categoryId)?.name ?? '기타'} 할 일 $goal번',
    ChallengeKind.habit => '습관 $goal번 지키기',
    ChallengeKind.busyDays => '하루에 3개 이상 끝낸 날 $goal일',
    ChallengeKind.checklist => '체크리스트 $goal개 끝내기',
    ChallengeKind.hard => "'상' 난이도 할 일 $goal개",
    ChallengeKind.lifeTime => '${lifeTime?.label ?? '펫의 시간대'}에 할 일 $goal개',
    ChallengeKind.everyDay => '할 일을 끝낸 날 $goal일',
    ChallengeKind.weekend => '주말에 할 일 $goal개',
  };
}

/// 이번 주에 끝낸 회차 하나 (취소한 회차는 넣지 않는다).
typedef ChallengeDone = ({
  String date,
  int hour,
  TodoType type,
  Difficulty difficulty,
  String? categoryId,
});

/// 주간 도전 규칙 (PRD 3.29). 수치는 초기값.
abstract final class ChallengeRules {
  /// 한 주의 도전 수.
  static const perWeek = 3;

  /// 도전 하나를 끝내면 받는 발자국.
  static const footprints = 1;

  /// 셋 다 끝내면 더 받는 발자국.
  static const allBonus = 1;

  /// '기타'는 고르지 않는다.
  static final _categories = [
    for (final c in todoCategories)
      if (c.id != 'etc') c.id,
  ];

  /// [weekStart](월요일)의 도전 3개. 주 시작일로만 정하므로 그 주 안에서는 늘 같다.
  static List<WeeklyChallenge> forWeek(String weekStart) {
    final random = Random(daysBetween('2000-01-03', weekStart));
    final kinds = [...ChallengeKind.values]..shuffle(random);
    return [
      for (final kind in kinds.take(perWeek))
        WeeklyChallenge(
          kind,
          categoryId: kind == ChallengeKind.category
              ? _categories[random.nextInt(_categories.length)]
              : null,
        ),
    ];
  }

  /// 진행 수치. [goal]을 넘을 수 있다.
  static int progress(
    WeeklyChallenge c,
    List<ChallengeDone> done, {
    required LifeTime lifeTime,
  }) {
    switch (c.kind) {
      case ChallengeKind.category:
        return done.where((d) => d.categoryId == c.categoryId).length;
      case ChallengeKind.habit:
        return done.where((d) => d.type == TodoType.repeat).length;
      case ChallengeKind.busyDays:
        final perDay = <String, int>{};
        for (final d in done) {
          perDay[d.date] = (perDay[d.date] ?? 0) + 1;
        }
        return perDay.values.where((n) => n >= 3).length;
      case ChallengeKind.checklist:
        return done.where((d) => d.type == TodoType.checklist).length;
      case ChallengeKind.hard:
        return done.where((d) => d.difficulty == Difficulty.high).length;
      case ChallengeKind.lifeTime:
        return done.where((d) => LifeTimeRules.at(d.hour) == lifeTime).length;
      case ChallengeKind.everyDay:
        return {for (final d in done) d.date}.length;
      case ChallengeKind.weekend:
        return done.where((d) {
          final weekday = DateTime.parse(d.date).weekday;
          return weekday == DateTime.saturday || weekday == DateTime.sunday;
        }).length;
    }
  }

  /// 이유 키.
  static String key(String weekStart, ChallengeKind kind) =>
      'challenge:$weekStart:${kind.name}';

  static String allKey(String weekStart) => 'challenge:$weekStart:all';
}
