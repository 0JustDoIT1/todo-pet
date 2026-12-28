import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/ui/pet_roamer.dart';

void main() {
  // 재현: 볼풀을 바닥 맨 위에 두면 쉬러 올라갈 자리가 영역 위로 벗어나 0으로 잘렸고,
  // 펫이 볼풀 아래(옆 소품 위)에서 잤다 (2026-12-28 에뮬레이터 확인).
  test('소품 위 자리는 영역 위로 펫 칸 높이만큼 나갈 수 있다', () {
    expect(
      standTopRatio(top: -60, areaHeight: 300, petBox: 120, onProp: true),
      closeTo(-0.2, 1e-9),
    );
    // 너무 위면 펫 칸 높이까지만
    expect(
      standTopRatio(top: -500, areaHeight: 300, petBox: 120, onProp: true),
      closeTo(-0.4, 1e-9),
    );
  });

  test('옆에 서는 자리는 지금처럼 영역 안', () {
    expect(
      standTopRatio(top: -60, areaHeight: 300, petBox: 120, onProp: false),
      0,
    );
    expect(
      standTopRatio(top: 900, areaHeight: 300, petBox: 120, onProp: false),
      1,
    );
    expect(
      standTopRatio(top: 150, areaHeight: 300, petBox: 120, onProp: true),
      0.5,
    );
  });
}
