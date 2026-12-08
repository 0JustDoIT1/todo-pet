import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/todo/ui/date_label.dart';

void main() {
  test('할일 시각을 오전·오후 12시간제로 보여준다', () {
    expect(timeLabel(0), '오전 12:00');
    expect(timeLabel(7 * 60 + 5), '오전 7:05');
    expect(timeLabel(12 * 60), '오후 12:00');
    expect(timeLabel(15 * 60), '오후 3:00');
    expect(timeLabel(23 * 60 + 59), '오후 11:59');
  });
}
