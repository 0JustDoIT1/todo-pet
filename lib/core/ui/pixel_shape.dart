import 'package:flutter/material.dart';

/// 경로를 [cell] 크기 도트 격자로 칠한다 (펫 그림처럼 계단식 굵은 외곽선).
/// 격자 칸 가운데가 경로 안이면 칠하고, 바깥과 맞닿은 칸은 [ink], 그 바로 위 안쪽 칸은
/// [shade](아래쪽 그늘), [light]가 있으면 왼쪽 위 안쪽 칸 하나에 빛, 나머지는 [fill].
void paintPixelPath(
  Canvas canvas,
  Path path,
  Rect r, {
  required double cell,
  required Color fill,
  required Color ink,
  Color? shade,
  Color? light,
}) {
  final cols = (r.width / cell).floor();
  final rows = (r.height / cell).floor();
  if (cols <= 0 || rows <= 0) return;
  final origin = Offset(
    r.left + (r.width - cols * cell) / 2,
    r.top + (r.height - rows * cell) / 2,
  );
  bool inside(int x, int y) {
    if (x < 0 || y < 0 || x >= cols || y >= rows) return false;
    return path.contains(origin + Offset((x + 0.5) * cell, (y + 0.5) * cell));
  }

  final grid = [
    for (var y = 0; y < rows; y++)
      [for (var x = 0; x < cols; x++) inside(x, y)],
  ];
  bool at(int x, int y) =>
      x >= 0 && y >= 0 && x < cols && y < rows && grid[y][x];
  bool edge(int x, int y) =>
      !at(x - 1, y) || !at(x + 1, y) || !at(x, y - 1) || !at(x, y + 1);

  // 빛: 맨 위 안쪽 줄의 왼쪽에서 두 번째 칸쯤
  int? lightX;
  int? lightY;
  if (light != null) {
    outer:
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        if (at(x, y) && !edge(x, y)) {
          lightX = x + 1;
          lightY = y;
          break outer;
        }
      }
    }
  }

  final paint = Paint()..isAntiAlias = false;
  // 칸 사이 틈이 보이지 않게 아주 조금 겹쳐 그린다.
  const bleed = 0.35;
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      if (!grid[y][x]) continue;
      final Color c;
      if (edge(x, y)) {
        c = ink;
      } else if (shade != null && edge(x, y + 1)) {
        c = shade;
      } else if (light != null &&
          ((x == lightX && y == lightY) ||
              (x == (lightX ?? 0) - 1 && y == (lightY ?? 0) + 1))) {
        c = light;
      } else {
        c = fill;
      }
      paint.color = c;
      canvas.drawRect(
        Rect.fromLTWH(
          origin.dx + x * cell,
          origin.dy + y * cell,
          cell + bleed,
          cell + bleed,
        ),
        paint,
      );
    }
  }
}

/// [paintPixelPath]로 [shape]를 칠하는 위젯용 그리개.
class PixelShapePainter extends CustomPainter {
  const PixelShapePainter({
    required this.shape,
    required this.shapeKey,
    required this.cell,
    required this.fill,
    required this.ink,
    this.shade,
    this.light,
  });

  final Path Function(Rect r) shape;

  /// 모양이 바뀌었는지 알아보는 값 (같으면 같은 모양).
  final Object shapeKey;
  final double cell;
  final Color fill;
  final Color ink;
  final Color? shade;
  final Color? light;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    paintPixelPath(
      canvas,
      shape(r),
      r,
      cell: cell,
      fill: fill,
      ink: ink,
      shade: shade,
      light: light,
    );
  }

  @override
  bool shouldRepaint(PixelShapePainter old) =>
      old.shapeKey != shapeKey ||
      old.cell != cell ||
      old.fill != fill ||
      old.ink != ink ||
      old.shade != shade ||
      old.light != light;
}
