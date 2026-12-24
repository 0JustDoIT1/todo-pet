import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../domain/streak_rules.dart';

/// 잔디·달력 한 칸. [label]은 칸 안 글자(달력의 날짜).
class HabitCell extends StatelessWidget {
  const HabitCell({
    super.key,
    required this.status,
    this.label,
    this.size = 34,
  });

  final HabitDayStatus status;
  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    // 결석 칸: 밝은 테마는 연한 베이지, 어두운 테마는 눈에 띄지 않게 어두운 선 색
    final absentFill = Theme.of(context).brightness == Brightness.dark
        ? context.palette.line
        : const Color(0xFFEADDD4);
    final (fill, border, fg) = switch (status) {
      HabitDayStatus.completed => (
        context.palette.pink,
        context.palette.pink,
        Colors.white,
      ),
      HabitDayStatus.absent => (
        absentFill,
        absentFill,
        context.palette.inkSoft,
      ),
      HabitDayStatus.frozen => (
        const Color(0xFFD6ECF7),
        const Color(0xFF9CCBE6),
        const Color(0xFF3D86B8),
      ),
      HabitDayStatus.pending => (
        context.palette.paper,
        context.palette.pink,
        context.palette.ink,
      ),
      HabitDayStatus.scheduled => (
        context.palette.paper,
        context.palette.line,
        context.palette.ink,
      ),
      HabitDayStatus.none => (
        Colors.transparent,
        Colors.transparent,
        context.palette.inkSoft,
      ),
    };
    final icon = switch (status) {
      HabitDayStatus.completed => Icons.check,
      HabitDayStatus.absent => Icons.close,
      HabitDayStatus.frozen => Icons.ac_unit,
      _ => null,
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: border, width: 1.5),
      ),
      child: label != null
          ? Text(
              label!,
              style: TextStyle(
                fontSize: 13,
                color: fg,
                fontWeight: status == HabitDayStatus.completed
                    ? FontWeight.bold
                    : null,
              ),
            )
          : icon == null
          ? null
          : Icon(icon, size: size * 0.55, color: fg),
    );
  }
}

/// 불꽃 + "연속 N일" 칩.
class StreakChip extends StatelessWidget {
  const StreakChip(this.days, {super.key});

  final int days;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: context.palette.pinkSoft,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        const Icon(
          Icons.local_fire_department,
          size: 14,
          color: Color(0xFFF07B3F),
        ),
        Text(
          '연속 $days일',
          style: const TextStyle(fontSize: 12, color: Color(0xFFD9534F)),
        ),
      ],
    ),
  );
}

/// 칸 색 설명. 프리즈는 판매를 멈춰서(2026-12-18) 보이는 칸에 프리즈 날이 있을 때만 설명한다.
class HabitLegend extends StatelessWidget {
  const HabitLegend({super.key, this.showFrozen = false});

  final bool showFrozen;

  @override
  Widget build(BuildContext context) {
    Widget item(HabitDayStatus s, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        HabitCell(status: s, size: 16),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        item(HabitDayStatus.completed, '완료'),
        item(HabitDayStatus.absent, '결석'),
        if (showFrozen) item(HabitDayStatus.frozen, '프리즈'),
        item(HabitDayStatus.pending, '오늘'),
        item(HabitDayStatus.scheduled, '예정'),
      ],
    );
  }
}
