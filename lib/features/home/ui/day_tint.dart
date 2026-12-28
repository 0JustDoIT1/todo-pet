import 'package:flutter/material.dart';

import '../domain/day_phase.dart';

/// 시간대마다 방 위에 덮는 색 (PRD 3.14). 화면 테마(밝게·어둡게)와 상관없이 같다.
/// 낮은 덮지 않는다. 색·진하기는 초기값. 밤 그림을 쓰면([nightArt]) 밤은 남색 15%만 (PRD 3.33).
Color? dayTint(DayPhase phase, {bool nightArt = false}) => switch (phase) {
  DayPhase.night when nightArt => const Color(
    0xFF1B2452,
  ).withValues(alpha: 0.15),
  DayPhase.dawn => const Color(0xFFFFA6C1).withValues(alpha: 0.18),
  DayPhase.day => null,
  DayPhase.evening => const Color(0xFFFF7A2E).withValues(alpha: 0.28),
  DayPhase.night => const Color(0xFF1B2452).withValues(alpha: 0.38),
};

/// 방 전체에 덮는 색. 눌림은 아래로 통과시킨다.
class DayTintLayer extends StatelessWidget {
  const DayTintLayer({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: ColoredBox(color: color));
}

/// 소품·펫처럼 방 위에 놓인 그림에 같은 색을 덮는다. 그림이 있는 픽셀에만 칠해지므로
/// 방 위에 색을 한 겹 덮은 것과 같게 보인다. [color]가 없으면(낮) 그대로 그린다.
class DayTinted extends StatelessWidget {
  const DayTinted({super.key, required this.color, required this.child});

  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = color;
    if (c == null) return child;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(c, BlendMode.srcATop),
      child: child,
    );
  }
}
