import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/pet_rules.dart';

void main() {
  test('탭 보상은 마지막으로 오른 뒤 1시간이 지나야 다시 오른다 (PRD 3.3)', () {
    final last = DateTime(2026, 11, 30, 9);
    bool can(DateTime now) => PetRules.canGainFromTap(
      tapCount: 1,
      tapDate: '2026-11-30',
      today: '2026-11-30',
      lastGainAt: last,
      now: now,
    );
    expect(can(last.add(const Duration(minutes: 59))), isFalse);
    expect(can(last.add(const Duration(hours: 1))), isTrue);
  });

  test('쿨타임이 지나도 하루 10회를 넘으면 오르지 않는다', () {
    expect(
      PetRules.canGainFromTap(
        tapCount: 10,
        tapDate: '2026-11-30',
        today: '2026-11-30',
        lastGainAt: DateTime(2026, 11, 30, 9),
        now: DateTime(2026, 11, 30, 20),
      ),
      isFalse,
    );
  });
}
