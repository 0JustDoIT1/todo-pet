import 'package:flutter/material.dart';

/// 계열별 도트 발자국 (일기 카드 도장). 그림 파일 없이 작은 점 격자를 칠한다.
/// `#`이 칠할 칸. 모르는 계열은 고양이 발자국.
const _paws = <String, List<String>>{
  // 동글동글한 발가락 4개 + 둥근 발바닥
  'cat': [
    '..##.##..',
    '..##.##..',
    '.........',
    '##.....##',
    '##.###.##',
    '..#####..',
    '.#######.',
    '.#######.',
    '..##.##..',
  ],
  // 길쭉한 발가락 + 큰 발바닥
  'dog': [
    '.##...##.',
    '.##...##.',
    '.##...##.',
    '.........',
    '##.###.##',
    '##.###.##',
    '.#######.',
    '#########',
    '#########',
    '.###.###.',
  ],
  // 가는 발가락 4개 + 길쭉하고 둥근 발
  'rabbit': [
    '.#.#.#.#.',
    '.#.#.#.#.',
    '.........',
    '...###...',
    '..#####..',
    '..#####..',
    '..#####..',
    '..#####..',
    '..#####..',
    '...###...',
  ],
  // 바깥으로 벌어진 가는 발가락 + 작은 발바닥
  'hamster': [
    '#..#.#..#',
    '#..#.#..#',
    '.........',
    '...###...',
    '..#####..',
    '..#####..',
    '...###...',
  ],
  // 물갈퀴 세 갈래
  'penguin': [
    '#...#...#',
    '#...#...#',
    '##..#..##',
    '.##.#.##.',
    '.#######.',
    '..#####..',
    '...###...',
    '....#....',
  ],
  // 여우: 갸름한 타원 발 + 발가락 4개 (Phase 4 새 펫, 그림이 들어오면 상점에 나온다)
  'fox': [
    '...#.#...',
    '..##.##..',
    '.........',
    '.#.....#.',
    '.#.###.#.',
    '...###...',
    '..#####..',
    '..#####..',
    '...###...',
  ],
  // 병아리: 물갈퀴 없는 세 갈래 새 발 + 뒤 발가락
  'chick': [
    '#...#...#',
    '.#..#..#.',
    '..#.#.#..',
    '...###...',
    '....#....',
    '....#....',
    '....#....',
  ],
  // 곰: 굵은 발가락 5개 + 넓은 발바닥
  'bear': [
    '#.#.#.#.#',
    '#.#.#.#.#',
    '.........',
    '.#######.',
    '#########',
    '#########',
    '#########',
    '.#######.',
  ],
  // 고슴도치: 가는 손가락 5개가 모이는 작은 손 모양
  'hedgehog': ['#..#.#..#', '.#.#.#.#.', '..#####..', '..#####..', '...###...'],
};

/// [speciesId]의 발자국 격자. 모르는 계열은 고양이 것.
List<String> pawPattern(String speciesId) => _paws[speciesId] ?? _paws['cat']!;

/// [speciesId] 펫의 도트 발자국을 [size] 정사각형 안에 그린다.
class PawPrint extends StatelessWidget {
  const PawPrint({
    super.key,
    required this.speciesId,
    required this.color,
    this.size = 26,
  });

  final String speciesId;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _PawPainter(pawPattern(speciesId), color)),
  );
}

class _PawPainter extends CustomPainter {
  _PawPainter(this.rows, this.color);

  final List<String> rows;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // 가장 긴 쪽(10칸) 기준으로 칸 크기를 정해 모든 발자국이 같은 비율로 보이게 한다.
    final cell = size.shortestSide / 10;
    final w = rows.first.length * cell;
    final h = rows.length * cell;
    final ox = (size.width - w) / 2;
    final oy = (size.height - h) / 2;
    // 칸을 한 경로로 모아 한 번에 칠한다(반투명 색이 겹친 곳만 진해지지 않게).
    final path = Path();
    for (final (y, row) in rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (row[x] != '#') continue;
        path.addRect(Rect.fromLTWH(ox + x * cell, oy + y * cell, cell, cell));
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_PawPainter old) => old.rows != rows || old.color != color;
}
