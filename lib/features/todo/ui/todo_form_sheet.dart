import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../points/domain/point_rules.dart';
import '../domain/categories.dart';
import '../domain/todo_enums.dart';
import '../domain/todo_rules.dart';
import 'date_label.dart';

/// 상세 등록·수정 결과. [delete]가 true면 삭제 요청.
class TodoFormResult {
  const TodoFormResult.save(TodoDraft this.draft) : delete = false;
  const TodoFormResult.delete() : draft = null, delete = true;

  final TodoDraft? draft;
  final bool delete;
}

/// 상세 등록(새 할일) 또는 수정([initial]) 시트를 띄운다.
Future<TodoFormResult?> showTodoForm(
  BuildContext context, {
  required String defaultDate,
  Todo? initial,
  List<ChecklistItem> initialItems = const [],
}) => showModalBottomSheet<TodoFormResult>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _TodoFormSheet(
    defaultDate: defaultDate,
    initial: initial,
    initialItems: initialItems,
  ),
);

const _typeNames = {
  TodoType.oneTime: '한 번',
  TodoType.repeat: '반복',
  TodoType.checklist: '체크리스트',
};

class _TodoFormSheet extends StatefulWidget {
  const _TodoFormSheet({
    required this.defaultDate,
    required this.initial,
    required this.initialItems,
  });

  /// 새 할일의 기본 날짜 (수정할 때는 할일의 날짜를 쓴다).
  final String defaultDate;
  final Todo? initial;
  final List<ChecklistItem> initialItems;

  @override
  State<_TodoFormSheet> createState() => _TodoFormSheetState();
}

class _TodoFormSheetState extends State<_TodoFormSheet> {
  late final TextEditingController _title;
  late TodoType _type;
  late Difficulty _difficulty;
  String? _categoryId;
  late String _date;
  late int _weekdays;

  /// 알림 시각 (하루 중 몇 분째). 비면 시각 없음 (PRD 3.1).
  int? _timeMinute;
  late final List<TextEditingController> _items;

  /// 입력 문제: 칸을 알면 그 칸에, 모르면 저장 버튼 위에 보여준다.
  String? _error;
  TodoField? _errorField;

  String? _errorFor(TodoField field) => _errorField == field ? _error : null;

  void _clearError(TodoField field) {
    if (_errorField == field) {
      setState(() {
        _error = null;
        _errorField = null;
      });
    }
  }

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _title = TextEditingController(text: t?.title ?? '');
    _type = t?.type ?? TodoType.oneTime;
    _difficulty = t?.difficulty ?? Difficulty.mid;
    _categoryId = t?.categoryId;
    _date = t?.date ?? widget.defaultDate;
    _weekdays = t?.repeatWeekdays ?? TodoRules.everyDay;
    _timeMinute = t?.timeMinute;
    _items = [
      for (final i in widget.initialItems) TextEditingController(text: i.title),
      if (widget.initialItems.isEmpty) TextEditingController(),
    ];
  }

  @override
  void dispose() {
    _title.dispose();
    for (final c in _items) {
      c.dispose();
    }
    super.dispose();
  }

  TodoDraft get _draft => TodoDraft(
    type: _type,
    title: _title.text,
    difficulty: _difficulty,
    categoryId: _categoryId,
    date: _type == TodoType.repeat ? null : _date,
    repeatWeekdays: _type == TodoType.repeat ? _weekdays : null,
    timeMinute: _timeMinute,
    items: _type == TodoType.checklist ? [for (final c in _items) c.text] : [],
  );

  void _save() {
    final draft = _draft;
    try {
      TodoRules.validate(draft);
    } on AppException catch (e) {
      setState(() {
        _error = e.message;
        _errorField = e is InvalidTodo ? e.field : null;
      });
      return;
    }
    Navigator.pop(context, TodoFormResult.save(draft));
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('할일을 삭제할까요?'),
        content: const Text('받은 포인트와 지난 기록은 그대로 남아요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      Navigator.pop(context, const TodoFormResult.delete());
    }
  }

  Future<void> _pickDate() async {
    final p = _date.split('-').map(int.parse).toList();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(p[0], p[1], p[2]),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = keyFromDate(picked));
  }

  Future<void> _pickTime() async {
    // 제목 칸 포커스를 먼저 푼다. 안 그러면 고르는 창이 닫힐 때 제목 칸에 포커스가 돌아와
    // 키보드가 다시 올라온다.
    FocusManager.instance.primaryFocus?.unfocus();
    final now = TimeOfDay.now();
    final m = _timeMinute;
    final picked = await showTimePicker(
      context: context,
      helpText: '시간 선택',
      initialTime: m == null
          ? TimeOfDay(hour: now.hour, minute: 0)
          : TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (picked != null) {
      setState(() => _timeMinute = picked.hour * 60 + picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 4,
        // 키보드가 없을 때는 제스처 바 높이만큼 띄운다
        bottom:
            math.max(
              MediaQuery.viewInsetsOf(context).bottom,
              MediaQuery.viewPaddingOf(context).bottom,
            ) +
            16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: [
            // 제목 + 손글씨 밑줄·반짝 표시, 오른쪽 위 메모지 장식
            SizedBox(
              height: 64,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    bottom: 10,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HandUnderline(
                          color: palette.pink.withValues(alpha: 0.35),
                          child: Text(
                            _isEdit ? '할 일 수정' : '할 일 추가',
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 2),
                          child: SparkMarks(),
                        ),
                      ],
                    ),
                  ),
                  const Positioned(right: 4, top: 4, child: _StickyNote()),
                ],
              ),
            ),
            TextField(
              controller: _title,
              autofocus: !_isEdit,
              decoration: InputDecoration(
                hintText: '제목',
                errorText: _errorFor(TodoField.title),
              ),
              onChanged: (_) => _clearError(TodoField.title),
            ),
            // 종류는 등록할 때만 고를 수 있다. 수정할 때는 글자로만 보여준다
            // (비활성 버튼은 선택된 칸이 보이지 않음).
            SectionHeader(
              icon: Icons.eco,
              title: _isEdit ? '유형 · ${_typeNames[_type]}' : '유형',
            ),
            if (!_isEdit)
              SegmentedButton<TodoType>(
                segments: [
                  for (final t in TodoType.values)
                    ButtonSegment(value: t, label: Text(_typeNames[t]!)),
                ],
                selected: {_type},
                // 선택 아이콘이 있으면 '체크리스트'가 두 줄로 꺾여 뺀다.
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
            SectionHeader(
              icon: Icons.pets,
              iconColor: palette.pink,
              title: '난이도',
            ),
            SegmentedButton<Difficulty>(
              showSelectedIcon: false,
              segments: [
                for (final (d, name) in [
                  (Difficulty.low, '하'),
                  (Difficulty.mid, '중'),
                  (Difficulty.high, '상'),
                ])
                  ButtonSegment(
                    value: d,
                    label: Text('$name ${PointRules.basePoints(d)}P'),
                  ),
              ],
              selected: {_difficulty},
              onSelectionChanged: (s) => setState(() => _difficulty = s.first),
            ),
            if (_type == TodoType.repeat) ...[
              const SectionHeader(icon: Icons.repeat, title: '반복 요일'),
              Wrap(
                spacing: 6,
                children: [
                  for (var i = 0; i < 7; i++)
                    FilterChip(
                      label: Text(weekdayName(i)),
                      selected: _weekdays & (1 << i) != 0,
                      side: _errorFor(TodoField.weekdays) == null
                          ? null
                          : BorderSide(
                              color: theme.colorScheme.error,
                              width: 1.5,
                            ),
                      onSelected: (on) {
                        _clearError(TodoField.weekdays);
                        setState(
                          () => _weekdays = on
                              ? _weekdays | (1 << i)
                              : _weekdays & ~(1 << i),
                        );
                      },
                    ),
                  if (_errorFor(TodoField.weekdays) case final message?)
                    _FieldError(message),
                ],
              ),
            ],
            // 날짜 | 시각 한 칸. 시각은 선택: 정하면 그 시각에 알림, 비우면 그날 안에만 하면 된다.
            Container(
              decoration: BoxDecoration(
                color: palette.paper,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.line, width: 1.5),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    if (_type != TodoType.repeat) ...[
                      Expanded(
                        child: _BoxButton(
                          icon: Icons.event,
                          label: dateLabel(_date),
                          onTap: _pickDate,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        indent: 12,
                        endIndent: 12,
                        color: palette.line,
                      ),
                    ],
                    Expanded(
                      child: _BoxButton(
                        icon: Icons.schedule,
                        label: _timeMinute == null
                            ? '시각 (선택)'
                            : timeLabel(_timeMinute!),
                        soft: _timeMinute == null,
                        onTap: _pickTime,
                        trailing: _timeMinute == null
                            ? null
                            : IconButton(
                                tooltip: '시각 지우기',
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    setState(() => _timeMinute = null),
                                icon: const Icon(Icons.close, size: 18),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SectionHeader(
              icon: Icons.sell,
              title: '카테고리',
              trailingLine: true,
              trailing: Text(
                '(선택)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.inkSoft,
                ),
              ),
            ),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              items: [
                const DropdownMenuItem(value: null, child: Text('없음')),
                for (final c in todoCategories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            if (_type == TodoType.checklist) ...[
              const SectionHeader(icon: Icons.checklist, title: '항목'),
              for (final (i, c) in _items.indexed)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: c,
                        decoration: InputDecoration(
                          hintText: '항목 ${i + 1}',
                          // 하위항목이 하나도 없으면 첫 칸에 표시
                          errorText: i == 0 ? _errorFor(TodoField.items) : null,
                        ),
                        onChanged: (_) => _clearError(TodoField.items),
                      ),
                    ),
                    IconButton(
                      tooltip: '항목 삭제',
                      onPressed: _items.length == 1
                          ? null
                          : () => setState(() => _items.removeAt(i).dispose()),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  ],
                ),
              TextButton.icon(
                onPressed: () =>
                    setState(() => _items.add(TextEditingController())),
                icon: const Icon(Icons.add),
                label: const Text('항목 추가'),
              ),
            ],
            // 칸을 모르는 문제(예: 저장 중 오류)만 여기에
            if (_error != null &&
                (_errorField == null ||
                    _errorField == TodoField.date ||
                    _errorField == TodoField.category))
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 4),
            Row(
              spacing: 10,
              children: [
                if (_isEdit)
                  OutlinedButton(
                    onPressed: _confirmDelete,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(88, 52),
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(
                        color: theme.colorScheme.error,
                        width: 1.5,
                      ),
                    ),
                    child: const Text('삭제'),
                  ),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      textStyle: theme.textTheme.titleLarge,
                    ),
                    child: const Text('저장'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 날짜·시각 칸 안의 누르는 부분: 아이콘 + 글.
class _BoxButton extends StatelessWidget {
  const _BoxButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.soft = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool soft;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(
          spacing: 8,
          children: [
            Icon(icon, size: 22, color: palette.ink),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: soft ? palette.inkSoft : palette.ink,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// 오른쪽 위 메모지 장식: 살짝 기운 종이 + 연두 테이프 + 발바닥.
class _StickyNote extends StatelessWidget {
  const _StickyNote();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IgnorePointer(
      child: Transform.rotate(
        angle: 0.14,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 62,
              height: 50,
              decoration: BoxDecoration(
                color: palette.butter.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: palette.line,
                    blurRadius: 4,
                    offset: const Offset(1, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(Icons.pets, size: 22, color: palette.sage),
            ),
            Positioned(
              top: -8,
              child: WashiTape(
                width: 36,
                height: 14,
                angle: -0.08,
                color: palette.sage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 칸 밑 오류 문구 (입력 칸의 errorText와 같은 모양).
class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 4),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
