/// 홈 위젯 버튼이 앱을 열 때 넘기는 주소 (PRD 3.16).
/// Android 위젯 클래스(TodoPetWidgetProvider.kt ADD_TODO_URI)와 같아야 한다.
abstract final class WidgetLinks {
  /// '+ 할 일' 버튼: 앱을 열면서 할 일 등록 창을 띄운다.
  static final addTodo = Uri.parse('todopet://add-todo');

  /// [uri]가 '+ 할 일' 버튼에서 왔는지. 위젯의 나머지 부분을 누르면 주소가 없다(null).
  static bool isAddTodo(Uri? uri) =>
      uri != null && uri.scheme == addTodo.scheme && uri.host == addTodo.host;
}
