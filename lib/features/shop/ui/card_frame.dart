import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/pet_wear.dart';

/// 카드 테두리 (PRD 3.25, 교환소). 그림 파일 없이 코드로 그린다:
/// 테두리 선 + 네 귀퉁이(일부는 위 가운데)에 도트 장식. 테마와 상관없이 같은 색.
class CardFramePainter extends CustomPainter {
  const CardFramePainter(this.style, {this.radius = 22, this.pixel = 3});

  final FrameStyle style;
  final double radius;

  /// 장식 도트 한 칸 크기.
  final double pixel;

  static const _pink = Color(0xFFFF8FB1);
  static const _pinkDeep = Color(0xFFE0567F);
  static const _mint = Color(0xFF7FD6B8);
  static const _mintDeep = Color(0xFF3FA889);
  static const _night = Color(0xFF8C86D9);
  static const _star = Color(0xFFFFD25A);
  static const _leaf = Color(0xFF7DBE6A);
  static const _flower = Color(0xFFFF9EB8);
  static const _sky = Color(0xFF8CC8F2);
  static const _cloud = Color(0xFFE6F4FF);
  static const _picnic = Color(0xFFF07C7C);
  static const _picnicDeep = Color(0xFFD25555);
  static const _gold = Color(0xFFE8B84A);
  static const _moon = Color(0xFFFFE79A);

  /// 테두리 선 색 (무지개는 그라디언트).
  static Color lineColor(FrameStyle style) => switch (style) {
    FrameStyle.ribbon => _pink,
    FrameStyle.check => _mint,
    FrameStyle.stars => _night,
    FrameStyle.vines => _leaf,
    FrameStyle.clouds => _sky,
    FrameStyle.rainbow => _pink,
    FrameStyle.picnic => _picnic,
    FrameStyle.night => _gold,
  };

  static const _bow = ['X...X', 'XX.XX', 'XXOXX', 'XX.XX', 'X...X'];
  static const _starDots = ['..X..', '.XXX.', 'XXXXX', '.XXX.', '.X.X.'];
  static const _leafDots = ['.L.', 'LFL', '.L.'];
  static const _cloudDots = ['..CC...', '.CCCCC.', 'CCCCCCC', '.CCCCC.'];
  static const _checkDots = ['XX..', 'XX..', '..XX', '..XX'];
  static const _ginghamDots = ['XOXO', 'OXOX', 'XOXO', 'OXOX'];
  static const _moonDots = ['.MMM.', 'MM...', 'MM...', 'MM...', '.MMM.'];

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 3.5;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    if (style == FrameStyle.rainbow) {
      line.shader = const SweepGradient(
        colors: [
          Color(0xFFFF8A8A),
          Color(0xFFFFC46B),
          Color(0xFFFFE66B),
          Color(0xFF8FDB8A),
          Color(0xFF7FC4F2),
          Color(0xFFB59AF0),
          Color(0xFFFF8A8A),
        ],
      ).createShader(Offset.zero & size);
    } else {
      line.color = lineColor(style);
    }
    canvas.drawRRect(rrect, line);

    // 장식은 둥근 귀퉁이 선 위에 놓는다.
    final inset = radius * (1 - math.cos(math.pi / 4)) + stroke / 2;
    final corners = [
      Offset(inset, inset),
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      Offset(size.width - inset, size.height - inset),
    ];
    switch (style) {
      case FrameStyle.ribbon:
        for (final c in corners.take(2)) {
          _dots(canvas, c, _bow, {'X': _pink, 'O': _pinkDeep});
        }
      case FrameStyle.check:
        for (final c in corners) {
          _dots(canvas, c, _checkDots, {'X': _mintDeep});
        }
      case FrameStyle.stars:
        for (final c in [...corners, Offset(size.width / 2, stroke / 2)]) {
          _dots(canvas, c, _starDots, {'X': _star});
        }
      case FrameStyle.vines:
        for (final c in [...corners, Offset(size.width / 2, stroke / 2)]) {
          _dots(canvas, c, _leafDots, {'L': _leaf, 'F': _flower});
        }
      case FrameStyle.clouds:
        for (final c in corners.take(2)) {
          _dots(canvas, c, _cloudDots, {'C': _cloud}, outline: _sky);
        }
      case FrameStyle.rainbow:
        for (final c in corners.take(2)) {
          _dots(canvas, c, _starDots, {'X': _star});
        }
      case FrameStyle.picnic:
        for (final c in corners) {
          _dots(canvas, c, _ginghamDots, {
            'X': _picnicDeep,
            'O': const Color(0xFFFFFFFF),
          });
        }
      case FrameStyle.night:
        _dots(canvas, corners[0], _moonDots, {'M': _moon}, outline: _gold);
        for (final c in [corners[1], Offset(size.width / 2, stroke / 2)]) {
          _dots(canvas, c, _starDots, {'X': _star});
        }
    }
  }

  /// 가운데가 [center]인 도트 무늬. [outline]이 있으면 한 칸 바깥에 테두리를 먼저 찍는다.
  void _dots(
    Canvas canvas,
    Offset center,
    List<String> rows,
    Map<String, Color> colors, {
    Color? outline,
  }) {
    final w = rows.first.length * pixel;
    final h = rows.length * pixel;
    final origin = center - Offset(w / 2, h / 2);
    void cell(int x, int y, Color color) => canvas.drawRect(
      Rect.fromLTWH(origin.dx + x * pixel, origin.dy + y * pixel, pixel, pixel),
      Paint()..color = color,
    );
    if (outline != null) {
      for (var y = 0; y < rows.length; y++) {
        for (var x = 0; x < rows[y].length; x++) {
          if (rows[y][x] == '.') continue;
          for (final (dx, dy) in const [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
            final nx = x + dx, ny = y + dy;
            final empty =
                ny < 0 ||
                ny >= rows.length ||
                nx < 0 ||
                nx >= rows[ny].length ||
                rows[ny][nx] == '.';
            if (empty) cell(nx, ny, outline);
          }
        }
      }
    }
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final color = colors[rows[y][x]];
        if (color != null) cell(x, y, color);
      }
    }
  }

  @override
  bool shouldRepaint(CardFramePainter old) =>
      old.style != style || old.radius != radius || old.pixel != pixel;
}

/// 작은 테두리 미리 보기 (내 펫 카드 고르기 칸, 상점 교환소 카드).
class CardFramePreview extends StatelessWidget {
  const CardFramePreview(this.style, {super.key, this.size = 56});

  final FrameStyle style;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size * 0.75,
    child: CustomPaint(
      painter: CardFramePainter(
        style,
        radius: size * 0.18,
        pixel: math.max(1.5, size / 28),
      ),
    ),
  );
}
