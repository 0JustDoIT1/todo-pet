import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../pet/ui/pet_flair_widgets.dart';
import '../../shop/domain/theme_set_rules.dart';

/// 테마 방 분위기 (PRD 3.33): 방 위쪽(벽·창)에서 작은 입자 몇 개가 천천히 움직인다.
/// 누를 수 없고 펫·소품을 가리지 않는다.
class ThemeAmbience extends StatefulWidget {
  const ThemeAmbience({super.key, required this.ambience});

  final Ambience ambience;

  /// 입자가 움직이는 높이(방 높이에 대한 비율, 벽 부분).
  static const band = 0.34;

  @override
  State<ThemeAmbience> createState() => _ThemeAmbienceState();
}

class _ThemeAmbienceState extends State<ThemeAmbience>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  /// 입자마다 자리·빠르기 (고정 씨앗이라 다시 그려도 같다).
  final _seeds = [
    for (var i = 0; i < AmbienceRules.count; i++)
      (
        x:
            (i + 0.5) / AmbienceRules.count +
            (math.Random(i).nextDouble() - 0.5) * 0.15,
        phase: math.Random(i + 7).nextDouble(),
        speed: 0.8 + math.Random(i + 13).nextDouble() * 0.5,
      ),
  ];

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight * ThemeAmbience.band;
          return AnimatedBuilder(
            animation: _ctl,
            builder: (context, _) => Stack(
              children: [
                for (var i = 0; i < _seeds.length; i++) _particle(i, w, h),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _particle(int i, double w, double h) {
    final s = _seeds[i];
    final t = (_ctl.value * s.speed + s.phase) % 1.0;
    const size = 14.0;
    double x = s.x * w;
    double y;
    double opacity;
    switch (widget.ambience.drift) {
      case AmbienceDrift.rise:
        y = h * (0.95 - t * 0.85);
        x += math.sin(t * math.pi * 2) * 8;
        opacity = math.sin(t * math.pi);
      case AmbienceDrift.fall:
        y = h * (0.05 + t * 0.9);
        x += math.sin(t * math.pi * 3 + i) * 14;
        opacity = math.min(1, math.sin(t * math.pi) * 1.6);
      case AmbienceDrift.float:
        y = h * (0.45 + math.sin(t * math.pi * 2 + i) * 0.28);
        x += math.cos(t * math.pi * 2 * 1.3 + i) * 22;
        opacity = 0.6 + 0.4 * math.sin(t * math.pi * 6 + i);
      case AmbienceDrift.twinkle:
        y = h * (0.2 + ((i * 0.37) % 0.7));
        opacity = math.max(0, math.sin(t * math.pi * 2));
    }
    final particle = widget.ambience.particle;
    return Positioned(
      left: x - size / 2,
      top: y - size / 2,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0) * 0.85,
        child: particle == null
            // 커피 김: 옅은 흰 동그라미가 오르며 커진다.
            ? Container(
                width: size * (0.6 + t * 0.6),
                height: size * (0.6 + t * 0.6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
              )
            : ParticleIcon(particle, size: size),
      ),
    );
  }
}
