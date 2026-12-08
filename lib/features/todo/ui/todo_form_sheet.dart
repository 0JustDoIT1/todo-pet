import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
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
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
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
          spacing: 16,
          children: [
            Text(
              _isEdit ? '할일 수정' : '할일 추가',
              style: theme.textTheme.titleLarge,
            ),
            TextField(
              controller: _title,
              autofocus: !_isEdit,
              decoration: InputDecoration(
                labelText: '제목',
                errorText: _errorFor(TodoField.title),
              ),
              onChanged: (_) => _clearError(TodoField.title),
            ),
            // 종류는 등록할 때만 고를 수 있다. 수정할 때는 글자로만 보여준다
            // (비활성 버튼은 선택된 칸이 보이지 않음).
            if (_isEdit)
              Text('종류: ${_typeNames[_type]}', style: theme.textTheme.bodyLarge)
            else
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
            SegmentedButton<Difficulty>(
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
            if (_type == TodoType.repeat)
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
              )
            else
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event),
                label: Text(dateLabel(_date)),
              ),
            // 시각은 선택: 정하면 그 시각에 알림, 비우면 그날 안에만 하면 된다.
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      _timeMinute == null
                          ? '시각 (선택)'
                          : '${timeLabel(_timeMinute!)}에 알림',
                    ),
                  ),
                ),
                if (_timeMinute != null)
                  IconButton(
                    tooltip: '시각 지우기',
                    onPressed: () => setState(() => _timeMinute = null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: '카테고리 (선택)'),
              items: [
                const DropdownMenuItem(value: null, child: Text('없음')),
                for (final c in todoCategories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            if (_type == TodoType.checklist) ...[
              for (final (i, c) in _items.indexed)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: c,
                        decoration: InputDecoration(
                          labelText: '항목 ${i + 1}',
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
            Row(
              children: [
                if (_isEdit)
                  TextButton(
                    onPressed: _confirmDelete,
                    child: Text(
                      '삭제',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                const Spacer(),
                FilledButton(onPressed: _save, child: const Text('저장')),
              ],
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
