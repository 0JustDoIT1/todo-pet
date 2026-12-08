import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/text/josa.dart';

void main() {
  test('과/와는 끝 글자 받침으로 고른다', () {
    expect(Josa.and('냥이'), '냥이와');
    expect(Josa.and('콩'), '콩과');
    expect(Josa.and('Max'), 'Max와');
  });
}
