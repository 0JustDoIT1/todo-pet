import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/home_widget/domain/widget_rules.dart';

void main() {
  WidgetTodo t(
    int id,
    String title, {
    bool repeat = false,
    bool done = false,
  }) => (id: id, title: title, repeat: repeat, done: done);

  test('오늘: 완료/전체와 남은 할일 제목 최대 3개', () {
    final day = WidgetRules.today('2026-12-07', [
      t(1, '청소', done: true),
      t(2, '빨래'),
      t(3, '운동', repeat: true),
      t(4, '독서'),
      t(5, '장보기'),
    ]);
    expect(day.done, 1);
    expect(day.total, 5);
    expect(day.remaining, ['빨래', '운동', '독서']);
    expect(day.toJson(), {
      'date': '2026-12-07',
      'done': 1,
      'total': 5,
      'remaining': ['빨래', '운동', '독서'],
    });
  });

  test('할일이 없으면 0/0, 다 하면 남은 제목 없음', () {
    expect(WidgetRules.today('2026-12-07', []).total, 0);
    final done = WidgetRules.today('2026-12-07', [t(1, '청소', done: true)]);
    expect(done.remaining, isEmpty);
    expect(done.done, 1);
  });

  test('내일: 오늘 못 끝낸 원타임은 이월, 끝낸 것·오늘 반복은 빠지고 내일 할일이 붙는다', () {
    final day = WidgetRules.tomorrow(
      '2026-12-08',
      today: [t(1, '청소', done: true), t(3, '빨래'), t(4, '물 마시기', repeat: true)],
      scheduled: [t(2, '병원'), t(4, '물 마시기', repeat: true)],
    );
    expect(day.date, '2026-12-08');
    expect(day.done, 0);
    expect(day.total, 3);
    // 만든 순서(id)대로
    expect(day.remaining, ['병원', '빨래', '물 마시기']);
  });
}
