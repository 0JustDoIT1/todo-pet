import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../shop/domain/pet_flair.dart';
import '../domain/pet_expression_rules.dart';
import 'paw_print.dart';
import 'pet_sprite.dart';

/// 그림이 있는 입자 (docs/ART_PROMPTS.md 19장, `assets/particles/<이름>.png`, 16×16).
/// 반딧불·무지개 발자국은 코드로 그린다. 그림이 없는 것은 비슷한 아이콘으로 대신 그린다.
final particleArtReady = {
  for (final p in Particle.values)
    if (p != Particle.firefly && p != Particle.rainbowPaw) p,
};

/// 입자 그림 경로 (파일 이름은 snake_case). 매 프레임 불리므로 한 번 만들어 둔다.
final _particleAssets = {
  for (final p in Particle.values)
    p:
        'assets/particles/'
        '${p.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')}.png',
};

String particleAsset(Particle p) => _particleAssets[p]!;

/// 그림이 오기 전 대신 쓰는 아이콘과 색 (방 그림 위라 테마와 상관없음).
const _fallback = <Particle, (IconData, Color)>{
  Particle.heart: (Icons.favorite, Color(0xFFF08BA0)),
  Particle.petal: (Icons.spa, Color(0xFFF5A3C0)),
  Particle.leaf: (Icons.eco, Color(0xFF7CB36A)),
  Particle.note: (Icons.music_note, Color(0xFF8A5A3C)),
  Particle.droplet: (Icons.water_drop, Color(0xFF7CC4F0)),
  Particle.star: (Icons.star_rounded, Color(0xFFF5C84B)),
  Particle.sparkle: (Icons.auto_awesome, Color(0xFFF2C14E)),
  Particle.bubble: (Icons.circle_outlined, Color(0xFFB9A6E8)),
  Particle.butterfly: (Icons.flutter_dash, Color(0xFFF2D16B)),
  Particle.cherryBlossom: (Icons.local_florist, Color(0xFFF6B3C8)),
  Particle.shell: (Icons.filter_vintage, Color(0xFFF4C7A1)),
  Particle.mapleLeaf: (Icons.eco, Color(0xFFE8743B)),
  Particle.snowflake: (Icons.ac_unit, Color(0xFF9CCDF0)),
  Particle.coin: (Icons.toll, Color(0xFFD9A93A)),
  Particle.moon: (Icons.brightness_2, Color(0xFFF2D27A)),
  Particle.bell: (Icons.notifications, Color(0xFFE6B33A)),
  Particle.clover: (Icons.eco, Color(0xFF6FBF5E)),
  Particle.feather: (Icons.air, Color(0xFFDCE6F2)),
  Particle.candy: (Icons.cookie_outlined, Color(0xFFF08BB4)),
  Particle.cloud: (Icons.cloud, Color(0xFFDDEBF7)),
  Particle.flour: (Icons.grain, Color(0xFFF4EEE2)),
  Particle.sawdust: (Icons.grain, Color(0xFFD9B27C)),
  Particle.foam: (Icons.bubble_chart, Color(0xFFCFE6F7)),
};

/// 무지개 발자국 색 (차례로 바뀐다).
const _rainbow = [
  Color(0xFFF2777A),
  Color(0xFFF5A35C),
  Color(0xFFF2CE5C),
  Color(0xFF8CCB6E),
  Color(0xFF6FB5E8),
  Color(0xFFA48BE0),
];

/// 입자 하나. [index]는 무지개 발자국 색을 고를 때 쓴다.
class ParticleIcon extends StatelessWidget {
  const ParticleIcon(
    this.particle, {
    super.key,
    this.size = 16,
    this.speciesId = 'cat',
    this.index = 0,
  });

  final Particle particle;
  final double size;
  final String speciesId;
  final int index;

  @override
  Widget build(BuildContext context) {
    switch (particle) {
      case Particle.rainbowPaw:
        return PawPrint(
          speciesId: speciesId,
          color: _rainbow[index % _rainbow.length],
          size: size,
        );
      case Particle.firefly:
        return SizedBox.square(
          dimension: size,
          child: Center(
            child: Container(
              width: size * 0.35,
              height: size * 0.35,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3A6),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFE066).withValues(alpha: 0.9),
                    blurRadius: size * 0.4,
                    spreadRadius: size * 0.08,
                  ),
                ],
              ),
            ),
          ),
        );
      default:
        if (particleArtReady.contains(particle)) {
          return Image.asset(
            particleAsset(particle),
            width: size,
            height: size,
            filterQuality: FilterQuality.none,
          );
        }
        final (icon, color) = _fallback[particle]!;
        return Icon(icon, size: size, color: color);
    }
  }
}

/// 펫이 생각하는 감정 아이콘: 풍선 + 머리 쪽으로 이어지는 작은 점 두 개 (PRD 3.5).
/// [style]로 풍선 모양을 바꾼다 (생각 풍선 꾸밈, PRD 3.27).
class ThoughtBubble extends StatelessWidget {
  const ThoughtBubble(
    this.emote, {
    super.key,
    this.style = BubbleStyle.round,
    this.iconSize = 28,
  });

  final Emote emote;
  final BubbleStyle style;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final ink = AppPalette.light.ink;
    final paper = Colors.white.withValues(alpha: 0.92);
    Widget dot(double d) => Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        color: paper,
        shape: BoxShape.circle,
        border: Border.all(color: ink, width: 1.2),
      ),
    );
    // 모양마다 아이콘이 들어갈 여백이 다르다.
    final pad = switch (style) {
      BubbleStyle.round || BubbleStyle.square => iconSize * 0.11,
      BubbleStyle.cloud => iconSize * 0.3,
      BubbleStyle.heart => iconSize * 0.36,
      BubbleStyle.flower => iconSize * 0.3,
      BubbleStyle.star => iconSize * 0.45,
      BubbleStyle.drop => iconSize * 0.32,
      BubbleStyle.lace => iconSize * 0.24,
      BubbleStyle.moon => iconSize * 0.24,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          painter: _BubblePainter(style, paper, ink),
          child: Padding(
            padding: EdgeInsets.all(pad),
            child: EmoteIcon(emote, size: iconSize),
          ),
        ),
        const SizedBox(height: 2),
        dot(iconSize * 0.25),
        const SizedBox(height: 1),
        dot(iconSize * 0.14),
        const SizedBox(height: 1),
      ],
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.style, this.fill, this.ink);

  final BubbleStyle style;
  final Color fill;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final path = bubblePath(style, r);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.style != style || old.fill != fill || old.ink != ink;
}

/// 풍선 모양 경로 ([r] 안).
Path bubblePath(BubbleStyle style, Rect r) {
  switch (style) {
    case BubbleStyle.drop:
      // 위가 뾰족한 물방울: 아래 큰 원 + 위 꼭짓점.
      final w = r.width;
      final h = r.height;
      return Path()
        ..moveTo(r.left + w / 2, r.top)
        ..cubicTo(
          r.left + w * 0.62,
          r.top + h * 0.22,
          r.right,
          r.top + h * 0.42,
          r.right,
          r.top + h * 0.64,
        )
        ..arcToPoint(
          Offset(r.left, r.top + h * 0.64),
          radius: Radius.circular(w / 2),
        )
        ..cubicTo(
          r.left,
          r.top + h * 0.42,
          r.left + w * 0.38,
          r.top + h * 0.22,
          r.left + w / 2,
          r.top,
        )
        ..close();
    case BubbleStyle.lace:
      // 둥근 네모 둘레에 작은 반원을 줄지어 붙인 레이스 모양.
      final inner = r.deflate(r.width * 0.08);
      var path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(inner, Radius.circular(r.width * 0.22)),
        );
      const n = 4;
      final rad = r.width * 0.09;
      // 귀퉁이는 둥근 네모 그대로 (원이 삐져나오지 않게).
      for (var k = 1; k < n; k++) {
        final t = k / n;
        for (final o in [
          Offset(inner.left + inner.width * t, inner.top),
          Offset(inner.left + inner.width * t, inner.bottom),
          Offset(inner.left, inner.top + inner.height * t),
          Offset(inner.right, inner.top + inner.height * t),
        ]) {
          path = Path.combine(
            PathOperation.union,
            path,
            Path()..addOval(Rect.fromCircle(center: o, radius: rad)),
          );
        }
      }
      return path;
    case BubbleStyle.moon:
      // 둥근 달 오른쪽 위를 조금 베어 낸 모양.
      final bite = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(r.right - r.width * 0.06, r.top + r.height * 0.06),
            radius: r.width * 0.24,
          ),
        );
      return Path.combine(PathOperation.difference, Path()..addOval(r), bite);
    case BubbleStyle.round:
      return Path()..addOval(r);
    case BubbleStyle.square:
      return Path()
        ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.width * 0.22)));
    case BubbleStyle.star:
      return const StarBorder(
        points: 5,
        innerRadiusRatio: 0.62,
        pointRounding: 0.45,
        valleyRounding: 0.2,
      ).getOuterPath(r);
    case BubbleStyle.flower:
      return const StarBorder(
        points: 6,
        innerRadiusRatio: 0.72,
        pointRounding: 0.6,
        valleyRounding: 0.4,
      ).getOuterPath(r);
    case BubbleStyle.cloud:
      // 가운데 원 + 둘레의 작은 원 6개를 합친다.
      var path = Path()..addOval(r.deflate(r.width * 0.14));
      final c = r.center;
      final rad = r.width * 0.33;
      for (var k = 0; k < 6; k++) {
        final a = k * math.pi / 3;
        final o = c + Offset(math.cos(a), math.sin(a)) * rad;
        path = Path.combine(
          PathOperation.union,
          path,
          Path()..addOval(Rect.fromCircle(center: o, radius: r.width * 0.19)),
        );
      }
      return path;
    case BubbleStyle.heart:
      final w = r.width;
      final h = r.height;
      final x = r.left;
      final y = r.top;
      return Path()
        ..moveTo(x + w / 2, y + h * 0.98)
        ..cubicTo(
          x - w * 0.12,
          y + h * 0.55,
          x + w * 0.02,
          y,
          x + w / 2,
          y + h * 0.26,
        )
        ..cubicTo(
          x + w * 0.98,
          y,
          x + w * 1.12,
          y + h * 0.55,
          x + w / 2,
          y + h * 0.98,
        )
        ..close();
  }
}

/// 상점·교환소·내 펫 카드에서 보여 주는 꾸밈 미리 보기.
class FlairPreview extends StatelessWidget {
  const FlairPreview(
    this.flair, {
    super.key,
    this.size = 56,
    this.speciesId = 'cat',
  });

  final PetFlair flair;
  final double size;
  final String speciesId;

  @override
  Widget build(BuildContext context) {
    final p = flair.particle;
    switch (flair.slot) {
      case FlairSlot.bubble:
        return SizedBox.square(
          dimension: size,
          child: FittedBox(
            child: ThoughtBubble(
              Emote.heart,
              style: flair.bubbleStyle ?? BubbleStyle.round,
            ),
          ),
        );
      case FlairSlot.trail:
        // 가운데에서 톡 퍼져 나가는 입자 여섯 개
        final s = size * 0.26;
        return SizedBox.square(
          dimension: size,
          child: Stack(
            children: [
              for (var k = 0; k < 6; k++)
                Positioned(
                  left:
                      size / 2 +
                      math.cos(k * math.pi / 3 - math.pi / 2) * size * 0.33 -
                      s / 2,
                  top:
                      size / 2 +
                      math.sin(k * math.pi / 3 - math.pi / 2) * size * 0.33 -
                      s / 2,
                  child: Transform.rotate(
                    angle: (k - 2.5) * 0.25,
                    child: ParticleIcon(
                      p!,
                      size: s,
                      speciesId: speciesId,
                      index: k,
                    ),
                  ),
                ),
            ],
          ),
        );
      case FlairSlot.aura:
        // 동그란 자리 둘레에 떠 있는 입자 네 개
        final s = size * 0.28;
        return SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * 0.42,
                height: size * 0.42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppPalette.light.pinkSoft,
                ),
              ),
              for (var k = 0; k < 4; k++)
                Transform.translate(
                  offset:
                      Offset(
                        math.cos(k * math.pi / 2 + 0.6),
                        math.sin(k * math.pi / 2 + 0.6),
                      ) *
                      size *
                      0.34,
                  child: ParticleIcon(p!, size: s, speciesId: speciesId),
                ),
            ],
          ),
        );
    }
  }
}
