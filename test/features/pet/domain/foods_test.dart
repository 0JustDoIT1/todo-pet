import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/foods.dart';

void main() {
  test('단계별 메뉴 이름이 바뀌고 가격·효과는 같다 (PRD 3.3)', () {
    final basic = foodById('basic')!;
    expect(basic.nameFor(1), '젖병');
    expect(basic.nameFor(2), '기본 사료');
    expect(basic.nameFor(3), '고급 사료');
    expect(basic.nameFor(5), '고급 사료'); // 4단계 이상은 3단계 메뉴
    expect(basic.price, 10);
  });

  test('모든 등급이 단계 3개의 메뉴를 갖는다', () {
    for (final f in foods) {
      expect(f.menu.length, 3);
    }
  });
}
