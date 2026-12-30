import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/streak_rules.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../../core/ui/pill_tab_bar.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/pet_sprite.dart';
import '../../points/domain/point_rules.dart';
import '../data/habit_service.dart';
import '../data/todo_service.dart';
import '../domain/categories.dart';
import '../domain/todo_enums.dart';
import '../../store/ui/point_shop_sheet.dart';
import 'category_style.dart';
import 'date_label.dart';
import 'habit_detail_screen.dart';
import 'habit_widgets.dart';
import 'month_calendar.dart';
import 'todo_form_sheet.dart';
import 'todo_providers.dart';

/// 할일 화면 (PRD F2): 오늘 / 캘린더 / 습관 / 완료. 등록은 '새 할 일 추가하기' 줄에서.
class TodoScreen extends ConsumerWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).value;
    final today = dateKey(ref.watch(nowProvider)());

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('할일'),
          actions: [
            if (balance != null)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: PointPillButton(balance),
              ),
          ],
          bottom: const PillTabBar(labels: ['오늘', '캘린더', '습관', '완료']),
        ),
        body: TabBarView(
          children: [
            _TodayTab(today: today),
            _CalendarTab(today: today),
            const _HabitTab(),
            const _HistoryTab(),
          ],
        ),
      ),
    );
  }
}

/// 등록 화면을 열고, 저장하면 추가한다. 홈의 첫 할일 안내에서도 쓴다.
Future<void> addTodo(
  BuildContext context,
  WidgetRef ref,
  String defaultDate,
) async {
  final result = await showTodoForm(context, defaultDate: defaultDate);
  final draft = result?.draft;
  if (draft == null || !context.mounted) return;
  await runTodoAction(context, ref, () async {
    await ref.read(todoServiceProvider).add(draft);
    return null; // 목록에 바로 보임
  });
}

/// '새 할 일 추가하기' 줄.
class _AddRow extends ConsumerWidget {
  const _AddRow({required this.date});

  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
    child: Material(
      color: context.palette.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.palette.line, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => addTodo(context, ref, date),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.palette.pink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
              Text(
                '새 할 일 추가하기',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.palette.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 오늘 진행률 카드: 날짜, 완료/전체, 막대, 활성 펫 얼굴.
class _ProgressCard extends ConsumerWidget {
  const _ProgressCard({required this.today, required this.items});

  final String today;
  final List<TodayTodo> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = items.where((t) => t.isCompleted).length;
    final total = items.length;
    final pet = ref.watch(activePetProvider).value;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    dateLabel(today),
                    style: textTheme.bodySmall?.copyWith(
                      color: context.palette.inkSoft,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      style: textTheme.titleLarge,
                      children: [
                        const TextSpan(text: '오늘 '),
                        TextSpan(
                          text: '$done',
                          style: TextStyle(color: context.palette.pink),
                        ),
                        TextSpan(text: '/$total 완료'),
                      ],
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : done / total,
                      minHeight: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (pet != null)
              PetSprite(
                speciesId: pet.pet.speciesId,
                stage: pet.pet.stage,
                skinId: pet.pet.skinId,
                cell: done == total && total > 0
                    ? SpriteCell.happy
                    : SpriteCell.neutral,
                size: 64,
              ),
          ],
        ),
      ),
    );
  }
}

class _TodayTab extends ConsumerWidget {
  const _TodayTab({required this.today});

  final String today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todayTodosProvider);
    return todos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('불러오지 못했어요: $e')),
      data: (items) => ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        children: [
          _ProgressCard(today: today, items: items),
          _AddRow(date: today),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: _PetEmpty(
                ref.watch(hasAnyTodoProvider).value == false
                    ? '아직 등록한 할 일이 없어요.\n할일을 적고 끝내면 포인트를 받아요.'
                    : '오늘 할일을 등록해 보세요',
              ),
            ),
          for (final item in items) _TodoTile(item: item, today: today),
        ],
      ),
    );
  }
}

/// 캘린더: 날짜를 고르면 그날 할일. 오늘만 완료할 수 있고 다른 날은 보기만 한다.
class _CalendarTab extends ConsumerStatefulWidget {
  const _CalendarTab({required this.today});

  final String today;

  @override
  ConsumerState<_CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends ConsumerState<_CalendarTab> {
  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(calendarDateProvider) ?? widget.today;
    final p = selected.split('-').map(int.parse).toList();
    final isToday = selected == widget.today;
    final todos = ref.watch(dateTodosProvider(selected));

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      children: [
        MonthCalendar(
          selected: DateTime(p[0], p[1], p[2]),
          today: _localDate(widget.today),
          onSelected: (d) =>
              ref.read(calendarDateProvider.notifier).select(keyFromDate(d)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: SectionHeader(
            title: dateLabel(selected),
            icon: Icons.event_note_rounded,
          ),
        ),
        // 지난 날짜에 추가하면 바로 지연 할일이 되므로 오늘·앞으로만 추가한다.
        if (daysBetween(widget.today, selected) >= 0) _AddRow(date: selected),
        ...todos.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [Text('불러오지 못했어요: $e')],
          data: (items) => items.isEmpty
              ? [
                  Center(
                    child: EmptyNotice(
                      art: Icon(
                        Icons.event_available_outlined,
                        size: 48,
                        color: context.palette.sage,
                      ),
                      text: '이날 할 일이 없어요',
                    ),
                  ),
                ]
              : isToday
              ? [
                  for (final item in items)
                    _TodoTile(item: item, today: widget.today),
                ]
              : [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: GroupCard(
                      children: [
                        for (final item in items) _ReadOnlyTile(item: item),
                      ],
                    ),
                  ),
                ],
        ),
      ],
    );
  }
}

/// 오늘이 아닌 날의 할일 (보기만).
class _ReadOnlyTile extends StatelessWidget {
  const _ReadOnlyTile({required this.item});

  final TodayTodo item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, label, color) = switch (item.status) {
      OccurrenceStatus.completed => (Icons.check_circle, '완료', scheme.primary),
      OccurrenceStatus.absent => (Icons.cancel_outlined, '결석', scheme.error),
      OccurrenceStatus.canceled => (Icons.undo, '취소', scheme.outline),
      null => (Icons.circle_outlined, '예정', scheme.outline),
    };
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      child: Row(
        spacing: 12,
        children: [
          Icon(icon, color: color),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.todo.title, style: text.bodyLarge),
                Text(
                  '${PointRules.basePoints(item.todo.difficulty)}P'
                  '${item.todo.deletedAt != null ? ' · 삭제됨' : ''}',
                  style: text.bodySmall?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(label, style: text.labelMedium?.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}

/// 습관 보기 (PRD F7): 반복 할일마다 최근 7일 잔디와 현재 스트릭. 누르면 습관 상세.
class _HabitTab extends ConsumerWidget {
  const _HabitTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(habitsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('불러오지 못했어요: $e')),
          data: (habits) => habits.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: _PetEmpty('반복 할일을 만들면\n여기서 습관으로 볼 수 있어요'),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  children: [
                    for (final h in habits) _HabitCard(habit: h),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: HabitLegend(
                        showFrozen: habits.any(
                          (h) => h.recentDays.any(
                            (d) => d.status == HabitDayStatus.frozen,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit});

  final HabitSummary habit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HabitDetailScreen(todoId: habit.todo.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      habit.todo.title,
                      style: textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (habit.streak > 0) StreakChip(habit.streak),
                  Icon(Icons.chevron_right, color: context.palette.inkSoft),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final d in habit.recentDays)
                    Column(
                      spacing: 4,
                      children: [
                        Text(
                          weekdayName(weekdayIndex(d.date)),
                          style: textTheme.bodySmall?.copyWith(
                            color: context.palette.inkSoft,
                          ),
                        ),
                        HabitCell(status: d.status),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 완료 기록: 최근 완료한 순서, 날짜별로 묶는다.
class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(completedHistoryProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('불러오지 못했어요: $e')),
          data: (items) {
            if (items.isEmpty) {
              return const Center(child: _PetEmpty('아직 완료한 할 일이 없어요'));
            }
            final palette = context.palette;
            final text = Theme.of(context).textTheme;
            // 날짜별로 묶어 날짜 띠지 + 묶음 카드
            final groups = <(String, List<Widget>)>[];
            for (final h in items) {
              if (groups.isEmpty || groups.last.$1 != h.date) {
                groups.add((h.date, []));
              }
              final t = h.completedAt.toLocal();
              groups.last.$2.add(
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(Icons.check_circle_rounded, color: palette.pink),
                      Expanded(
                        child: Text(h.todo.title, style: text.bodyLarge),
                      ),
                      Text(
                        '${t.hour.toString().padLeft(2, '0')}:'
                        '${t.minute.toString().padLeft(2, '0')}',
                        style: text.bodySmall?.copyWith(color: palette.inkSoft),
                      ),
                    ],
                  ),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                for (final (date, rows) in groups) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DatePill(dateLabel(date)),
                  ),
                  const SizedBox(height: 8),
                  GroupCard(children: rows),
                  const SizedBox(height: 16),
                ],
              ],
            );
          },
        );
  }
}

/// 빈 칸 안내: 기쁜 얼굴의 활성 펫 + 문구.
class _PetEmpty extends ConsumerWidget {
  const _PetEmpty(this.text);

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(activePetProvider).value;
    return EmptyNotice(
      art: pet == null
          ? Icon(Icons.pets, size: 48, color: context.palette.sage)
          : PetSprite(
              speciesId: pet.pet.speciesId,
              stage: pet.pet.stage,
              skinId: pet.pet.skinId,
              cell: SpriteCell.happy,
              size: 80,
            ),
      text: text,
    );
  }
}

/// 할일 카드: 체크박스, 제목, 칩(카테고리·반복·체크리스트·지연), 포인트. 누르면 수정.
class _TodoTile extends ConsumerWidget {
  const _TodoTile({required this.item, required this.today});

  final TodayTodo item;
  final String today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todo = item.todo;
    final service = ref.read(todoServiceProvider);
    final textTheme = Theme.of(context).textTheme;
    final done = item.isCompleted;

    final checkbox = Transform.scale(
      scale: 1.3,
      child: Checkbox(
        value: done,
        onChanged: (checked) => runCompletion(
          context,
          ref,
          checked == true
              ? () => service.complete(todo.id)
              : () => service.cancel(todo.id),
          categoryId: checked == true ? todo.categoryId : null,
        ),
      ),
    );

    final chips = Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        if (todo.timeMinute case final minute?)
          _Chip(Icons.alarm, timeLabel(minute)),
        if (categoryById(todo.categoryId) case final c?)
          // 카테고리 칩 바탕은 테마와 상관없이 연한 색이라 글자도 늘 밝은 테마의 진한 색
          _Chip(
            categoryStyle(c.id).$1,
            c.name,
            background: categoryStyle(c.id).$2,
            foreground: AppPalette.light.ink,
          ),
        if (todo.type == TodoType.repeat)
          _Chip(Icons.repeat, weekdaysLabel(todo.repeatWeekdays ?? 0)),
        if (item.streak > 0) StreakChip(item.streak),
        if (todo.type == TodoType.checklist)
          _Chip(
            Icons.checklist,
            '${item.items.where((i) => i.checked).length}/${item.items.length}',
          ),
        if (item.delayDays > 0)
          _Chip(
            Icons.schedule,
            '${item.delayDays}일 지연',
            background: context.palette.pinkSoft,
            foreground: const Color(0xFFD9534F),
          ),
      ],
    );

    return Card(
      color: done ? context.palette.pinkSoft : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _edit(context, ref),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              checkbox,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        todo.title,
                        style: textTheme.titleMedium?.copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: done ? context.palette.inkSoft : null,
                        ),
                      ),
                    ),
                    if (chips.children.isNotEmpty) chips,
                    // 체크리스트 하위항목은 카드 안에서 바로 체크한다.
                    for (final i in item.items)
                      InkWell(
                        onTap: () => runCompletion(
                          context,
                          ref,
                          () => service.setItemChecked(i.id, !i.checked),
                          categoryId: i.checked ? null : todo.categoryId,
                        ),
                        child: Row(
                          spacing: 6,
                          children: [
                            Icon(
                              i.checked
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                              size: 20,
                              color: i.checked
                                  ? context.palette.pink
                                  : context.palette.inkSoft,
                            ),
                            Expanded(
                              child: Text(
                                i.title,
                                style: textTheme.bodyMedium?.copyWith(
                                  decoration: i.checked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _PointTag(PointRules.basePoints(todo.difficulty)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final result = await showTodoForm(
      context,
      defaultDate: today,
      initial: item.todo,
      initialItems: item.items,
    );
    if (result == null || !context.mounted) return;
    final service = ref.read(todoServiceProvider);
    await runTodoAction(context, ref, () async {
      if (result.delete) {
        await service.delete(item.todo.id);
        return '할일을 삭제했어요';
      }
      await service.update(item.todo.id, result.draft!);
      return null; // 목록에 바로 보임
    });
  }
}

/// 아이콘 + 글자 칩.
class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.text, {this.background, this.foreground});

  final IconData icon;
  final String text;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? context.palette.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? context.palette.cream,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icon, size: 14, color: fg),
          Text(text, style: TextStyle(fontSize: 12, color: fg)),
        ],
      ),
    );
  }
}

/// 오른쪽 포인트 표시 "10 P".
class _PointTag extends StatelessWidget {
  const _PointTag(this.points);

  final int points;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: context.palette.butter,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: context.palette.line, width: 1.5),
    ),
    child: Text('$points P', style: Theme.of(context).textTheme.titleSmall),
  );
}

/// 'yyyy-MM-dd' → 현지 DateTime(자정).
DateTime _localDate(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}
