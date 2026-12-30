import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'pixel_shape.dart';
import 'point_pill.dart';

/// '+NP'를 [from]에서 포인트 칩으로 날린다 (PRD 3.22). [to]가 없으면 지금 보이는 포인트 칩으로.
/// 칩을 못 찾으면 아무것도 하지 않는다.
void flyPoints(
  BuildContext context, {
  required int amount,
  required Offset from,
  Offset? to,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  final target = to ?? PointPill.visibleCenter();
  if (overlay == null || target == null || amount <= 0) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => FlyingPoints(
      amount: amount,
      from: from,
      to: target,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

/// 할 일을 끝낸 뒤 도트 동전이 줄지어 포인트 칩으로 쏟아지고, 출발한 자리에
/// '+NP'가 떠올랐다 사라진다 (PRD 3.22). 동전은 [PixelCoin].
class FlyingPoints extends StatefulWidget {
  const FlyingPoints({
    super.key,
    required this.amount,
    required this.from,
    required this.to,
    required this.onDone,
  });

  final int amount;
  final Offset from;
  final Offset to;
  final VoidCallback onDone;

  @override
  State<FlyingPoints> createState() => _FlyingPointsState();
}

class _FlyingPointsState extends State<FlyingPoints>
    with SingleTickerProviderStateMixin {
  /// 동전 하나가 날아가는 시간과 다음 동전이 출발하는 간격 (ms).
  static const _flight = 620;
  static const _gap = 70;

  late final int _coins = (widget.amount / 5).clamp(3, 6).round();
  late final _total = _flight + _gap * (_coins - 1) + 200;
  late final _ctl = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total),
  )..forward().whenComplete(widget.onDone);

  // 동전마다 처음에 튀어 오르는 방향을 조금씩 다르게
  late final _spread = [
    for (var k = 0; k < _coins; k++)
      Offset((math.Random(k * 31 + widget.amount).nextDouble() - 0.5) * 70, 0),
  ];

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _ctl,
      builder: (context, _) {
        final ms = _ctl.value * _total;
        return Stack(
          children: [
            for (var k = 0; k < _coins; k++)
              if (((ms - k * _gap) / _flight) case final raw
                  when raw > 0 && raw < 1)
                () {
                  final t = Curves.easeInOutCubic.transform(raw);
                  // 위로 톡 튀었다가(옆으로 조금 퍼지며) 칩으로 빨려 들어간다
                  final lift = math.sin(raw * math.pi) * 56;
                  final side = _spread[k] * math.sin(raw * math.pi);
                  final p =
                      Offset.lerp(widget.from, widget.to, t)! +
                      side -
                      Offset(0, lift);
                  final scale = raw < 0.15
                      ? 0.6 + raw / 0.15 * 0.4
                      : 1 - (raw - 0.75).clamp(0, 1) * 1.2;
                  return Positioned(
                    left: p.dx - PixelCoin.size / 2,
                    top: p.dy - PixelCoin.size / 2,
                    child: Transform.scale(
                      scale: scale.clamp(0.4, 1.0),
                      child: const PixelCoin(),
                    ),
                  );
                }(),
            // '+NP': 출발한 자리에서 톡 튀어 위로 떠오르며 옅어진다
            () {
              final t = (ms / 900).clamp(0.0, 1.0);
              final pop = t < 0.2 ? Curves.easeOutBack.transform(t / 0.2) : 1.0;
              final rise = Curves.easeOutCubic.transform(t) * 34;
              final opacity = t < 0.6 ? 1.0 : (1 - t) / 0.4;
              return Positioned(
                left: widget.from.dx - 34,
                top: widget.from.dy - 52 - rise,
                width: 120,
                height: 40,
                child: Opacity(
                  opacity: opacity.clamp(0, 1),
                  child: Transform.scale(
                    scale: pop,
                    child: Center(child: _AmountText('+${widget.amount}P')),
                  ),
                ),
              );
            }(),
          ],
        );
      },
    ),
  );
}

/// 도트 동전 (진갈색 계단 외곽선 + 금빛 + 아래 그늘 + 왼쪽 위 빛).
class PixelCoin extends StatelessWidget {
  const PixelCoin({super.key});

  static const size = 22.0;

  @override
  Widget build(BuildContext context) {
    final ink = AppPalette.light.ink;
    final coin = AppPalette.light.coin;
    return CustomPaint(
      size: const Size.square(size),
      painter: PixelShapePainter(
        shape: (r) => Path()..addOval(r),
        shapeKey: 'coin',
        cell: 2,
        fill: coin,
        ink: ink,
        shade: Color.lerp(coin, ink, 0.35),
        light: const Color(0xFFFFF4C2),
      ),
    );
  }
}

/// '+NP' 글자: 굵은 글꼴에 진갈색 테두리, 안은 금빛 (도트 그림과 어울리게).
class _AmountText extends StatelessWidget {
  const _AmountText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    );
    return Stack(
      children: [
        Text(
          text,
          style: base?.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..strokeJoin = StrokeJoin.miter
              ..color = AppPalette.light.ink,
          ),
        ),
        Text(text, style: base?.copyWith(color: AppPalette.light.coin)),
      ],
    );
  }
}
