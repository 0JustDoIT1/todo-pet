import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/home/domain/day_phase.dart';
import 'package:todo_pet/features/home/ui/day_tint.dart';
import 'package:todo_pet/features/home/ui/room_background.dart';

void main() {
  test('밤 그림은 밤에, 그림이 있는 배경만 쓴다 (PRD 3.33)', () {
    for (final phase in DayPhase.values) {
      for (final id in ['bg_default', 'bg_cafe']) {
        expect(
          DayPhaseRules.usesNightArt(phase, id),
          phase == DayPhase.night && DayPhaseRules.nightArt.contains(id),
        );
      }
    }
  });

  test('밤 그림을 쓰면 남색을 15%만 덮는다', () {
    expect(dayTint(DayPhase.night)!.a, closeTo(0.38, 0.01));
    expect(dayTint(DayPhase.night, nightArt: true)!.a, closeTo(0.15, 0.01));
    expect(dayTint(DayPhase.day, nightArt: true), isNull);
    expect(dayTint(DayPhase.evening, nightArt: true)!.a, closeTo(0.28, 0.01));
  });

  test('밤 그림 경로는 <id>_night.png', () {
    expect(roomBackgroundAsset('bg_cafe'), 'assets/backgrounds/bg_cafe.png');
    expect(
      roomBackgroundAsset('bg_cafe', night: true),
      'assets/backgrounds/bg_cafe_night.png',
    );
  });
}
