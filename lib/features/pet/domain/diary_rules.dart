import '../../../core/date/date_key.dart';
import '../../../core/text/josa.dart';

/// 일기 하루치를 만드는 재료 (PRD 3.13). 이름은 화면에 보일 글자로 미리 바꿔 넣는다.
class DiaryDayInput {
  const DiaryDayInput({
    required this.date,
    this.adopted = false,
    this.grewTo,
    this.bondTo,
    this.friendLevelTo,
    this.foundFoodName,
    this.foundRoomName,
    this.foundCategoryName,
    this.rhythmTypeName,
    this.lifeTimeName,
    this.attendanceStreak,
    this.completed = 0,
    this.bestFoodName,
    this.fedCount = 0,
    this.roomThemeId,
  });

  /// 이날 지낸 테마 방 (ItemTheme 이름, Phase 6).
  final String? roomThemeId;

  /// 'yyyy-MM-dd'
  final String date;

  /// 이날 함께하기 시작했는지.
  final bool adopted;

  /// 이날 오른 가장 높은 단계.
  final int? grewTo;

  /// 이날 오른 가장 높은 단짝 단계 (1 친한 친구, 2 단짝).
  final int? bondTo;

  /// 이날 오른 가장 높은 우정 레벨 (Phase 5).
  final int? friendLevelTo;

  /// 이날 알게 된 좋아하는 먹이·방 이름.
  final String? foundFoodName;
  final String? foundRoomName;

  /// 이날 알게 된 좋아하는 할일 카테고리 이름 (Phase 4).
  final String? foundCategoryName;

  /// 이날 생활 리듬에 맞춰 바뀐 시간대 이름 (예: '아침형', Phase 5).
  final String? rhythmTypeName;

  /// 이날 펫의 생활 시간대에 할 일을 많이(3개 이상) 끝냈으면 그 시간대 이름 (예: '아침').
  final String? lifeTimeName;

  /// 이날 기준 출석 스트릭 (완료한 날만). 기념일(3·7·30)일 때만 문장이 된다.
  final int? attendanceStreak;

  /// 이날 완료한 할일 수.
  final int completed;

  /// 이날 먹은 가장 좋은 먹이 이름과 먹은 횟수.
  final String? bestFoodName;
  final int fedCount;
}

/// 일기 하루치.
/// 일기 문장 종류. 화면에서 문장 앞 아이콘을 고를 때 쓴다.
enum DiaryKind {
  adopted,
  grew,
  bond,
  foundFood,
  foundRoom,
  foundCategory,
  rhythm,
  streak,
  room,
  completed,
  lifeTime,
  ate,
}

/// 일기 한 문장.
class DiaryLine {
  const DiaryLine(this.kind, this.text);

  final DiaryKind kind;
  final String text;
}

class DiaryDay {
  const DiaryDay({required this.date, required this.entries});

  final String date;
  final List<DiaryLine> entries;

  List<String> get lines => [for (final e in entries) e.text];

  /// 특별한 일(입양·성장·단짝·취향 발견·스트릭 기념)이 있던 날. 화면에서 펫 도장을 기쁜 얼굴로 찍는다.
  bool get special => entries.any(
    (e) =>
        e.kind != DiaryKind.ate &&
        e.kind != DiaryKind.completed &&
        e.kind != DiaryKind.lifeTime &&
        e.kind != DiaryKind.room,
  );
}

/// 펫 일기 문장 규칙 (PRD 3.13). 할일 제목은 쓰지 않는다.
abstract final class DiaryRules {
  /// 하루 최대 문장 수.
  static const maxLines = 3;

  /// 출석 스트릭 기념일.
  static const streakMilestones = {3, 7, 30};

  /// 테마 방에서 지낸 날 문장 (PRD 3.33). 키는 ItemTheme 이름.
  static const roomLines = {
    'cafe': '오늘은 카페에서 커피 향을 맡았어!',
    'camping': '오늘은 캠핑장에서 모닥불을 쬐었어!',
    'winter': '오늘은 오두막에서 포근하게 지냈어!',
    'hanok': '오늘은 한옥 마루에서 바람을 쐬었어!',
    'summer': '오늘은 시원한 계곡에서 더위를 식혔어!',
    'playroom': '오늘은 놀이방에서 신나게 놀았어!',
    'study': '오늘은 서재에서 책 냄새를 맡았어!',
    'greenhouse': '오늘은 온실에서 꽃구경을 했어!',
    'bakery': '오늘은 빵집에서 갓 구운 빵 냄새를 맡았어!',
    'music': '오늘은 음악실에서 노래를 들었어!',
    'workshop': '오늘은 공방에서 만들기 구경을 했어!',
    'bathroom': '오늘은 욕실에서 뽀송뽀송 씻었어!',
  };

  /// 생활 시간대 문장을 쓰는 그 시간대 완료 수.
  static const lifeTimeLineCount = 3;

  /// 하루치 문장. 특별한 일(입양·성장·단짝·취향 발견·스트릭 기념) → 완료 → 먹이 순으로
  /// [maxLines]개까지. 쓸 것이 없으면 빈 목록.
  static List<String> lines(DiaryDayInput d) => [
    for (final e in entries(d)) e.text,
  ];

  /// [lines]와 같은 문장을 종류와 함께.
  static List<DiaryLine> entries(DiaryDayInput d) {
    final streak = d.attendanceStreak;
    final grewTo = d.grewTo;
    final bondTo = d.bondTo;
    final friendLevel = d.friendLevelTo;
    final foundFood = d.foundFoodName;
    final foundRoom = d.foundRoomName;
    final foundCategory = d.foundCategoryName;
    final bestFood = d.bestFoodName;
    final rhythm = d.rhythmTypeName;
    final lifeTime = d.lifeTimeName;
    final lines = <DiaryLine>[
      if (d.adopted) DiaryLine(DiaryKind.adopted, '오늘부터 함께하게 됐어! 앞으로 잘 부탁해.'),
      if (grewTo != null) DiaryLine(DiaryKind.grew, '오늘 $grewTo단계로 쑥 자랐어!'),
      if (bondTo == 1) DiaryLine(DiaryKind.bond, '우리 이제 친한 친구야! 더 많이 놀아 줄게.'),
      if (bondTo != null && bondTo >= 2)
        DiaryLine(DiaryKind.bond, '오늘부터 우린 단짝이야! 언제나 함께할게.'),
      if (friendLevel != null)
        DiaryLine(
          DiaryKind.bond,
          friendLevel >= 10
              ? '우정 레벨 10! 우린 이제 평생 친구야.'
              : '우정 레벨 $friendLevel! 날마다 더 가까워지고 있어.',
        ),
      if (foundFood != null)
        DiaryLine(
          DiaryKind.foundFood,
          '내가 ${Josa.object(foundFood)} 제일 좋아하는 걸 들켰어!',
        ),
      if (foundRoom != null)
        DiaryLine(DiaryKind.foundRoom, '$foundRoom에 있으면 기분이 정말 좋아!'),
      if (foundCategory != null)
        DiaryLine(DiaryKind.foundCategory, '$foundCategory 할 일을 같이 하면 제일 신나!'),
      if (rhythm != null)
        DiaryLine(DiaryKind.rhythm, '요즘 같이 지내다 보니 나도 $rhythm이 됐어!'),
      if (streak != null && streakMilestones.contains(streak))
        DiaryLine(DiaryKind.streak, '벌써 $streak일 연속으로 함께 해냈어!'),
      if (roomLines[d.roomThemeId] case final room?)
        DiaryLine(DiaryKind.room, room),
      if (d.completed >= 5)
        DiaryLine(
          DiaryKind.completed,
          '오늘 할 일을 ${d.completed}개나 같이 끝냈어. 정말 대단해!',
        )
      else if (d.completed > 0)
        DiaryLine(DiaryKind.completed, '오늘 할 일 ${d.completed}개를 같이 끝냈어!'),
      if (lifeTime != null)
        DiaryLine(DiaryKind.lifeTime, '오늘 $lifeTime에 같이 할 일을 많이 했어!'),
      if (bestFood != null)
        DiaryLine(
          DiaryKind.ate,
          d.fedCount > 1
              ? '맛있는 ${Josa.object(bestFood)} 먹었어. 오늘은 ${d.fedCount}번이나 먹었어!'
              : '맛있는 ${Josa.object(bestFood)} 먹었어!',
        ),
    ];
    return lines.take(maxLines).toList();
  }

  /// 날짜마다 일기를 만들고 최근 날짜부터 돌려준다. 문장이 없는 날은 뺀다.
  static List<DiaryDay> days(Iterable<DiaryDayInput> inputs) {
    final result = [
      for (final d in inputs)
        if (entries(d) case final l when l.isNotEmpty)
          DiaryDay(date: d.date, entries: l),
    ];
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  /// 날짜 제목: '오늘 · 12월 4일 금요일', '어제 · …', 그 전은 '12월 2일 수요일'.
  /// 올해가 아니면 연도도 붙인다.
  static String dateLabel(String date, String today) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    final p = date.split('-').map(int.parse).toList();
    final weekday = weekdays[DateTime.utc(p[0], p[1], p[2]).weekday - 1];
    final year = date.substring(0, 4) == today.substring(0, 4)
        ? ''
        : '${p[0]}년 ';
    final label = '$year${p[1]}월 ${p[2]}일 $weekday요일';
    return switch (daysBetween(date, today)) {
      0 => '오늘 · $label',
      1 => '어제 · $label',
      _ => label,
    };
  }
}
