import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/ui/time_wheel_sheet.dart';

void main() {
  test('분을 가까운 5분 단위로 맞춘다', () {
    expect(
      roundToWheel(const TimeOfDay(hour: 9, minute: 7)),
      const TimeOfDay(hour: 9, minute: 5),
    );
    expect(
      roundToWheel(const TimeOfDay(hour: 9, minute: 8)),
      const TimeOfDay(hour: 9, minute: 10),
    );
    expect(
      roundToWheel(const TimeOfDay(hour: 21, minute: 0)),
      const TimeOfDay(hour: 21, minute: 0),
    );
  });

  test('58분은 다음 시각, 23:58은 0:00이 된다', () {
    expect(
      roundToWheel(const TimeOfDay(hour: 9, minute: 58)),
      const TimeOfDay(hour: 10, minute: 0),
    );
    expect(
      roundToWheel(const TimeOfDay(hour: 23, minute: 58)),
      const TimeOfDay(hour: 0, minute: 0),
    );
  });
}
