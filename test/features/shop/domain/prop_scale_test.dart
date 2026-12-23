import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/shop/domain/prop_scale.dart';
import 'package:todo_pet/features/shop/domain/shop_items.dart';

void main() {
  test('표에 없는 소품은 1.0, 큰 것은 1보다 크고 작은 것은 1보다 작다', () {
    expect(propScale('prop_cushion'), 1.0);
    expect(propScale('prop_tent'), greaterThan(1));
    expect(propScale('prop_books'), lessThan(1));
  });

  test('모든 소품 배율은 0.5~1.5 안', () {
    for (final item in shopItems.where((i) => i.kind == ItemKind.prop)) {
      expect(propScale(item.id), inInclusiveRange(0.5, 1.5), reason: item.id);
    }
  });
}
