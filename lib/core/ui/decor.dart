import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// 화면 꾸밈 부품 (다듬기 4차 시안). 그림 파일 없이 코드로 그린다.

/// 섹션 제목: 왼쪽 동그란 아이콘 칩 + 제목 + 오른쪽으로 이어지는 가는 선(선택).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.trailingLine = true,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final Color? iconColor;
  final bool trailingLine;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      spacing: 8,
      children: [
        if (icon != null)
          Icon(icon, size: 20, color: iconColor ?? palette.sage),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (trailingLine)
          Expanded(child: Container(height: 1.2, color: palette.line))
        else
          const Spacer(),
        ?trailing,
      ],
    );
  }
}

/// 제목 아래 손으로 그은 듯한 둥근 밑줄. [child] 글자 아래에 반쯤 겹쳐 그린다.
class HandUnderline extends StatelessWidget {
  const HandUnderline({super.key, required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.palette.sage.withValues(alpha: 0.55);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -2,
          right: -6,
          bottom: -3,
          height: 7,
          child: CustomPaint(painter: _UnderlinePainter(c)),
        ),
        child,
      ],
    );
  }
}

class _UnderlinePainter extends CustomPainter {
  _UnderlinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height * 0.7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * 0.02, size.height * 0.6)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.25,
        size.width * 0.98,
        size.height * 0.5,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) => old.color != color;
}

/// 체크무늬 마스킹 테이프. 화면 모서리 장식으로 비스듬히 놓는다.
class WashiTape extends StatelessWidget {
  const WashiTape({
    super.key,
    this.width = 96,
    this.height = 28,
    this.color,
    this.angle = -0.6,
  });

  final double width;
  final double height;
  final Color? color;
  final double angle;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Transform.rotate(
      angle: angle,
      child: CustomPaint(
        size: Size(width, height),
        painter: _TapePainter(color ?? context.palette.pink),
      ),
    ),
  );
}

class _TapePainter extends CustomPainter {
  _TapePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // 찢은 듯한 톱니 끝 모양으로 자른 뒤 체크무늬를 칠한다.
    const teeth = 4;
    final h = size.height / teeth;
    final outline = Path()..moveTo(0, 0);
    outline.lineTo(size.width, 0);
    for (var i = 0; i < teeth; i++) {
      outline
        ..lineTo(size.width - 3, h * i + h / 2)
        ..lineTo(size.width, h * (i + 1));
    }
    outline.lineTo(0, size.height);
    for (var i = teeth; i > 0; i--) {
      outline
        ..lineTo(3, h * i - h / 2)
        ..lineTo(0, h * (i - 1));
    }
    outline.close();
    canvas.save();
    canvas.clipPath(outline);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: 0.22),
    );
    final cell = size.height / 3;
    final check = Paint()..color = color.withValues(alpha: 0.30);
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = 0; x * cell < size.width; x++) {
        if ((x + y).isEven) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), check);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TapePainter old) => old.color != color;
}

/// 흰 바탕 둥근 묶음 카드: 줄들 사이에 가는 구분선을 넣는다.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.children, this.color, this.border});

  final List<Widget> children;
  final Color? color;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: color ?? palette.paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border ?? palette.line, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: palette.line.withValues(alpha: 0.5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: palette.line,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// 짧은 강조 표시 세 줄 (\\ | /). 제목·그림 옆에 놓는 반짝 표시.
class SparkMarks extends StatelessWidget {
  const SparkMarks({super.key, this.size = 18, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _SparkPainter(color ?? context.palette.pink),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.12
      ..strokeCap = StrokeCap.round;
    final c = Offset(0, size.height);
    for (final a in [-1.25, -0.8, -0.35]) {
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + d * size.width * 0.45,
        c + d * size.width * 0.9,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.color != color;
}

/// 점선 테두리 상자 (통계 펫 한마디).
class DashedBox extends StatelessWidget {
  const DashedBox({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.palette.paper,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.palette.line, width: 1.5),
    ),
    padding: const EdgeInsets.all(5),
    child: CustomPaint(
      painter: _DashPainter(context.palette.line),
      child: Padding(
        padding: padding ?? const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: child,
      ),
    ),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(15)),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// 가로 점선 (화면 제목 아래 구분).
class DashedLine extends StatelessWidget {
  const DashedLine({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1.5),
    painter: _HDashPainter(context.palette.line),
  );
}

class _HDashPainter extends CustomPainter {
  _HDashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_HDashPainter old) => old.color != color;
}

/// 메뉴 묶음 제목: 손글씨 밑줄을 그은 제목 (백업·데이터 화면 등).
class MenuTitle extends StatelessWidget {
  const MenuTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, top: 6),
    child: Align(
      alignment: Alignment.centerLeft,
      child: HandUnderline(
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    ),
  );
}

/// [GroupCard] 안의 한 줄: 아이콘·제목(·보조 글)·오른쪽 값·꺾쇠.
/// [danger]면 빨간 글씨. [onTap]이 없으면 누를 수 없는 줄.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.danger = false,
    this.chevron = true,
    this.trailing,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool danger;
  final bool chevron;

  /// 오른쪽 끝 위젯(스위치·버튼). 있으면 꺾쇠는 그리지 않는다.
  final Widget? trailing;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = danger ? Theme.of(context).colorScheme.error : palette.ink;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          trailing == null ? 14 : 6,
          12,
          trailing == null ? 14 : 6,
        ),
        child: Row(
          spacing: 14,
          children: [
            Icon(icon, color: iconColor ?? color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.bodyLarge?.copyWith(color: color)),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodySmall?.copyWith(color: palette.inkSoft),
                    ),
                ],
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: text.bodySmall?.copyWith(color: palette.inkSoft),
              ),
            ?trailing,
            if (trailing == null && chevron && onTap != null)
              Icon(Icons.chevron_right, color: palette.inkSoft),
          ],
        ),
      ),
    );
  }
}

/// 빈 칸 안내: 그림(펫·아이콘) + 양옆 반짝 표시 + 문구 (+ 버튼).
class EmptyNotice extends StatelessWidget {
  const EmptyNotice({
    super.key,
    required this.art,
    required this.text,
    this.action,
  });

  final Widget art;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Transform.flip(flipX: true, child: const SparkMarks()),
            art,
            const SparkMarks(),
          ],
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.palette.inkSoft),
        ),
        ?action,
      ],
    ),
  );
}

/// 아래에서 올라오는 창 제목: 손글씨 밑줄 + 반짝 표시.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      HandUnderline(
        color: context.palette.pink.withValues(alpha: 0.4),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      ),
      const SizedBox(width: 2),
      SparkMarks(size: 14, color: context.palette.pink),
    ],
  );
}

/// 날짜 띠지: 연두 바탕 둥근 칸 + 달력 아이콘 (완료 기록·일기).
class DatePill extends StatelessWidget {
  const DatePill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 14, 5),
      decoration: BoxDecoration(
        color: palette.sageSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(Icons.calendar_today_outlined, size: 16, color: palette.pink),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// 달 넘김 동그라미 버튼.
class RoundNavButton extends StatelessWidget {
  const RoundNavButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: context.palette.pinkSoft,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, color: context.palette.pink),
        ),
      ),
    ),
  );
}
