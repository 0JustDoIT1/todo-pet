import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/now_provider.dart';
import '../../../core/ui/app_theme.dart';
import 'date_label.dart';
import 'habit_widgets.dart';
import 'todo_providers.dart';

/// 습관 상세 (PRD F7): 월별 달력, 그 달 달성률, 현재·최장 스트릭, 이전·다음 달 이동.
class HabitDetailScreen extends ConsumerStatefulWidget {
  const HabitDetailScreen({super.key, required this.todoId});

  final int todoId;

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = ref.read(nowProvider)();
    _month = DateTime(now.year, now.month);
  }

  void _move(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(
      habitMonthProvider((
        todoId: widget.todoId,
        year: _month.year,
        month: _month.month,
      )),
    );
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(data.value?.todo.title ?? '습관')),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('불러오지 못했어요: $e')),
        data: (m) {
          // 1일 앞의 빈칸 수 (월요일 시작).
          final lead = DateTime(m.year, m.month).weekday - 1;
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.outlined(
                      tooltip: '이전 달',
                      onPressed: () => _move(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    SizedBox(
                      width: 160,
                      child: Text(
                        '${m.year}년 ${m.month}월',
                        textAlign: TextAlign.center,
                        style: textTheme.titleLarge,
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: '다음 달',
                      onPressed: () => _move(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    spacing: 8,
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: Center(
                                child: Text(
                                  weekdayName(i),
                                  style: textTheme.titleSmall?.copyWith(
                                    color: i == 6
                                        ? const Color(0xFFD9534F)
                                        : i == 5
                                        ? const Color(0xFF5B7FC7)
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      GridView.count(
                        crossAxisCount: 7,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                        children: [
                          for (var i = 0; i < lead; i++) const SizedBox(),
                          for (var i = 0; i < m.days.length; i++)
                            Center(
                              child: HabitCell(
                                status: m.days[i].status,
                                label: '${i + 1}',
                                size: 38,
                              ),
                            ),
                        ],
                      ),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: HabitLegend(),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  spacing: 10,
                  children: [
                    _Stat(
                      '${m.month}월 달성률',
                      m.rate == null ? '-' : '${m.rate}%',
                    ),
                    _Stat('현재 스트릭', '${m.currentStreak}일'),
                    _Stat('최장 스트릭', '${m.longestStreak}일'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Text(
                  '반복 요일: ${weekdaysLabel(m.todo.repeatWeekdays ?? 0)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: context.palette.paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.palette.line, width: 1.5),
        ),
        child: Column(
          spacing: 4,
          children: [
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: context.palette.inkSoft,
              ),
            ),
            Text(value, style: textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
