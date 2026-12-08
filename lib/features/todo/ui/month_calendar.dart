import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';

/// 할일 캘린더 탭의 달력. 일요일부터 한 주를 그리고, 토요일은 파랑·일요일은 빨강 글자.
/// 고른 날은 분홍 동그라미, 오늘은 연분홍 동그라미. 화살표나 옆으로 밀어서 달을 넘긴다.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.selected,
    required this.today,
    required this.onSelected,
  });

  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = DateTime(widget.selected.year, widget.selected.month);

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];

  void _move(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Color? _weekdayColor(BuildContext context, int column) => switch (column) {
    0 => context.palette.sunday,
    6 => context.palette.saturday,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    // 이 달 1일이 몇 번째 칸인지 (일요일 = 0)
    final lead = DateTime(_month.year, _month.month).weekday % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final rows = ((lead + days) / 7).ceil();

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() < 200) return;
        _move(v < 0 ? 1 : -1);
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        decoration: BoxDecoration(
          color: palette.paper,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.line, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: palette.line.withValues(alpha: 0.6),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _NavButton(
                  tooltip: '지난달',
                  icon: Icons.chevron_left_rounded,
                  onTap: () => _move(-1),
                ),
                Expanded(
                  child: Center(
                    child: HandUnderline(
                      color: palette.pink.withValues(alpha: 0.45),
                      child: Text(
                        '${_month.year}년 ${_month.month}월',
                        style: text.titleLarge,
                      ),
                    ),
                  ),
                ),
                _NavButton(
                  tooltip: '다음 달',
                  icon: Icons.chevron_right_rounded,
                  onTap: () => _move(1),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // 요일 띠
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: palette.cream,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(
                      child: Center(
                        child: Text(
                          _weekdays[c],
                          style: text.labelLarge?.copyWith(
                            fontFamily: displayFont,
                            fontWeight: FontWeight.w400,
                            color: _weekdayColor(context, c) ?? palette.inkSoft,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (var r = 0; r < rows; r++)
              Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(child: _cell(context, r * 7 + c - lead + 1, c)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, int day, int column) {
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    if (day < 1 || day > days) return const SizedBox(height: 44);
    final date = DateTime(_month.year, _month.month, day);
    final palette = context.palette;
    final selected = _same(date, widget.selected);
    final today = _same(date, widget.today);
    return Semantics(
      button: true,
      selected: selected,
      label: '${date.month}월 $day일',
      child: InkResponse(
        onTap: () => widget.onSelected(date),
        radius: 22,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? palette.pink
                    : today
                    ? palette.pinkSoft
                    : null,
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: palette.pink.withValues(alpha: 0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                '$day',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: selected
                      ? Colors.white
                      : today
                      ? palette.pink
                      : _weekdayColor(context, column) ?? palette.ink,
                  fontWeight: selected || today ? FontWeight.w700 : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 달 넘김 동그라미 버튼.
class _NavButton extends StatelessWidget {
  const _NavButton({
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
