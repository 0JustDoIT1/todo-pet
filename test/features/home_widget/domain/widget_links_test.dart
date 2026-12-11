import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/home_widget/domain/widget_links.dart';

void main() {
  test("'+ 할 일' 버튼 주소만 등록 창을 띄운다", () {
    expect(WidgetLinks.isAddTodo(Uri.parse('todopet://add-todo')), isTrue);
    // 위젯의 나머지 부분을 누르면 주소가 없다
    expect(WidgetLinks.isAddTodo(null), isFalse);
    expect(WidgetLinks.isAddTodo(Uri.parse('')), isFalse);
    expect(WidgetLinks.isAddTodo(Uri.parse('todopet://other')), isFalse);
  });
}
