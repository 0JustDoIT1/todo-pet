import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';

/// 배경별 방 색 (그림이 들어오기 전 임시).
typedef RoomPalette = ({Color wall, Color floor, Color frame, Color window});

RoomPalette roomPaletteFor(String backgroundId) => switch (backgroundId) {
  'bg_mint' => (
    wall: const Color(0xFFD7F0E3),
    floor: const Color(0xFFE8D2B4),
    frame: const Color(0xFFFFFFFF),
    window: const Color(0xFFCDEBFA),
  ),
  'bg_night' => (
    wall: const Color(0xFFB9C6E4),
    floor: const Color(0xFFC9B8DF),
    frame: const Color(0xFF8D9CC8),
    window: const Color(0xFF3F4C7A),
  ),
  'bg_garden' => (
    wall: const Color(0xFFCBE8F7),
    floor: const Color(0xFFBFE3A8),
    frame: const Color(0xFFFFFFFF),
    window: const Color(0xFFCBE8F7),
  ),
  _ => (
    wall: AppColors.wall,
    floor: AppColors.floor,
    frame: const Color(0xFFE9A58C),
    window: const Color(0xFFBFE3F7),
  ),
};

/// 홈 맵의 방. 배경 그림(docs/ART_PROMPTS.md 5장)이 들어오기 전까지 배경마다 색만 바꿔
/// 코드로 그린다. 위쪽 [wallRatio]는 벽, 나머지는 바닥.
class RoomBackground extends StatelessWidget {
  const RoomBackground({super.key, this.backgroundId = 'bg_default'});

  static const wallRatio = 0.4;

  final String backgroundId;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RoomPainter(roomPaletteFor(backgroundId)),
    size: Size.infinite,
  );
}

class _RoomPainter extends CustomPainter {
  const _RoomPainter(this.palette);

  final RoomPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final floorTop = h * RoomBackground.wallRatio;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, floorTop),
      Paint()..color = palette.wall,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, floorTop, w, h - floorTop),
      Paint()..color = palette.floor,
    );

    // 바닥 타일: 가운데로 모이는 세로줄과 아래로 갈수록 넓어지는 가로줄.
    final tile = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    final vanish = Offset(w / 2, floorTop - h * 0.5);
    for (var i = -6; i <= 6; i++) {
      final bottomX = w / 2 + i * w / 5;
      final t = (floorTop - vanish.dy) / (h - vanish.dy);
      final topX = vanish.dx + (bottomX - vanish.dx) * t;
      canvas.drawLine(Offset(topX, floorTop), Offset(bottomX, h), tile);
    }
    var y = floorTop;
    var step = h * 0.05;
    while (y < h) {
      y += step;
      step *= 1.25;
      canvas.drawLine(Offset(0, y), Offset(w, y), tile);
    }

    // 걸레받이
    canvas.drawRect(
      Rect.fromLTWH(0, floorTop - 6, w, 8),
      Paint()..color = const Color(0xFFF2C2AE),
    );

    // 아치 창문
    final winW = w * 0.4;
    final winH = floorTop * 0.5;
    final left = w * 0.5 - winW / 2 + w * 0.2;
    final top = floorTop * 0.4;
    final window = RRect.fromRectAndCorners(
      Rect.fromLTWH(left, top, winW, winH),
      topLeft: Radius.circular(winW / 2),
      topRight: Radius.circular(winW / 2),
    );
    canvas.drawRRect(window.inflate(8), Paint()..color = palette.frame);
    canvas.drawRRect(window, Paint()..color = palette.window);
    final frame = Paint()
      ..color = palette.frame
      ..strokeWidth = 6;
    canvas.drawLine(
      Offset(left + winW / 2, top),
      Offset(left + winW / 2, top + winH),
      frame,
    );
    canvas.drawLine(
      Offset(left, top + winH * 0.55),
      Offset(left + winW, top + winH * 0.55),
      frame,
    );
  }

  @override
  bool shouldRepaint(covariant _RoomPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
