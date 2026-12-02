import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/ui/scaled_text.dart';

void main() {
  test('휴대폰 글씨 배율에 앱 배율을 곱한다', () {
    const scaler = MultipliedTextScaler(TextScaler.linear(1.2), 1.15);
    expect(scaler.scale(10), closeTo(13.8, 1e-9));
    expect(scaler, const MultipliedTextScaler(TextScaler.linear(1.2), 1.15));
  });
}
