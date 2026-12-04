import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/home/domain/day_phase.dart';

void main() {
  DayPhase at(int hour, [int minute = 0]) =>
      DayPhaseRules.at(DateTime(2026, 12, 4, hour, minute));

  test('시간대 경계 (PRD 3.14): 새벽 05~07·낮 07~17·저녁 17~19·밤 19~05', () {
    expect(at(4, 59), DayPhase.night);
    expect(at(5), DayPhase.dawn);
    expect(at(6, 59), DayPhase.dawn);
    expect(at(7), DayPhase.day);
    expect(at(16, 59), DayPhase.day);
    expect(at(17), DayPhase.evening);
    expect(at(18, 59), DayPhase.evening);
    expect(at(19), DayPhase.night);
    expect(at(0), DayPhase.night);
    expect(at(23, 59), DayPhase.night);
  });
}
