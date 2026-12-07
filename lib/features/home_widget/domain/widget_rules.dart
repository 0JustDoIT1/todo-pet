/// 홈 위젯에 보여 줄 하루 (PRD 3.16).
class WidgetDay {
  const WidgetDay({
    required this.date,
    required this.done,
    required this.total,
    required this.remaining,
  });

  /// 현지 'yyyy-MM-dd'. 위젯은 오늘 날짜와 같은 날을 골라 보여 준다.
  final String date;
  final int done;
  final int total;

  /// 남은 할일 제목, 앞에서부터 최대 [WidgetRules.maxTitles]개.
  final List<String> remaining;

  Map<String, Object> toJson() => {
    'date': date,
    'done': done,
    'total': total,
    'remaining': remaining,
  };
}

/// 위젯 계산에 쓰는 할일 한 줄. [done]은 그날 완료했는지.
typedef WidgetTodo = ({int id, String title, bool repeat, bool done});

/// 홈 위젯 내용 규칙 (PRD 3.16).
abstract final class WidgetRules {
  static const maxTitles = 3;

  /// 오늘 목록 그대로.
  static WidgetDay today(String date, List<WidgetTodo> items) =>
      _day(date, items);

  /// 자정이 지나면 보일 내일 목록. 앱을 열지 않아도 위젯이 자정에 바꿔 보여 줄 수 있게 미리 만든다.
  /// 오늘 못 끝낸 원타임·체크리스트(다음날 이월) + 내일로 정한 할일·내일 반복([scheduled]),
  /// 모두 아직 안 한 상태. 할일을 만든 순서(id)로.
  static WidgetDay tomorrow(
    String date, {
    required List<WidgetTodo> today,
    required List<WidgetTodo> scheduled,
  }) {
    final items = [
      for (final t in today)
        if (!t.repeat && !t.done) t,
      for (final t in scheduled)
        (id: t.id, title: t.title, repeat: t.repeat, done: false),
    ]..sort((a, b) => a.id.compareTo(b.id));
    return _day(date, items);
  }

  static WidgetDay _day(String date, List<WidgetTodo> items) => WidgetDay(
    date: date,
    done: items.where((t) => t.done).length,
    total: items.length,
    remaining: [
      for (final t in items)
        if (!t.done) t.title,
    ].take(maxTitles).toList(),
  );
}
