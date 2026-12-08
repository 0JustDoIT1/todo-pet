import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'decor.dart';

/// 시각 고르는 창: 아래에서 올라오는 창에 오전/오후·시·분 휠 3개(분은 5분 단위, 큰 글씨).
/// 할일 시각과 알림 시각에서 함께 쓴다. 취소하거나 닫으면 null.
Future<TimeOfDay?> showTimeWheel(
  BuildContext context, {
  required TimeOfDay initial,
  String title = '시간 선택',
}) {
  // 제목 칸 포커스를 먼저 푼다. 안 그러면 창이 닫힐 때 키보드가 다시 올라온다.
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<TimeOfDay>(
    context: context,
    showDragHandle: true,
    builder: (_) => _TimeWheelSheet(initial: initial, title: title),
  );
}

/// 휠의 분 간격.
const _minuteStep = 5;

/// 분을 5분 단위로 맞춘다 (휠이 5분 간격이라 처음 값도 맞아야 한다). 60이 되면 다음 시각.
TimeOfDay roundToWheel(TimeOfDay t) {
  final total =
      ((t.hour * 60 + t.minute) / _minuteStep).round() * _minuteStep % 1440;
  return TimeOfDay(hour: total ~/ 60, minute: total % 60);
}

class _TimeWheelSheet extends StatefulWidget {
  const _TimeWheelSheet({required this.initial, required this.title});

  final TimeOfDay initial;
  final String title;

  @override
  State<_TimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<_TimeWheelSheet> {
  late final TimeOfDay _start = roundToWheel(widget.initial);

  /// 0 = 오전, 1 = 오후
  late int _period = _start.hour ~/ 12;

  /// 0~11 (0은 12시)
  late int _hour = _start.hour % 12;

  /// 0~11 (5분 단위 순서)
  late int _minute = _start.minute ~/ _minuteStep;

  TimeOfDay get _value =>
      TimeOfDay(hour: _period * 12 + _hour, minute: _minute * _minuteStep);

  static const _itemExtent = 56.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = TextStyle(
      fontFamily: displayFont,
      fontSize: 32,
      color: palette.ink,
    );
    final line = BorderSide(
      color: palette.pink.withValues(alpha: 0.45),
      width: 1.5,
    );

    Widget wheel({
      required double width,
      required int count,
      required int initial,
      required String Function(int) label,
      required ValueChanged<int> onChanged,
      bool looping = true,
    }) => SizedBox(
      width: width,
      child: CupertinoPicker(
        scrollController: FixedExtentScrollController(initialItem: initial),
        itemExtent: _itemExtent,
        looping: looping,
        squeeze: 1.0,
        backgroundColor: Colors.transparent,
        // 고른 줄은 아래에 한 줄로 따로 그린다.
        selectionOverlay: const SizedBox.shrink(),
        onSelectedItemChanged: (i) => onChanged(i % count),
        children: [
          for (var i = 0; i < count; i++)
            Center(child: Text(label(i), style: style)),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        16 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: SheetTitle(widget.title),
          ),
          SizedBox(
            height: _itemExtent * 4.5,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 가운데 고른 줄: 옅은 분홍 띠 + 위아래 분홍 선
                Container(
                  height: _itemExtent,
                  decoration: BoxDecoration(
                    color: palette.pink.withValues(alpha: 0.08),
                    border: Border(top: line, bottom: line),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    wheel(
                      width: 92,
                      count: 2,
                      initial: _period,
                      looping: false,
                      label: (i) => i == 0 ? '오전' : '오후',
                      onChanged: (i) => _period = i,
                    ),
                    const SizedBox(width: 28),
                    wheel(
                      width: 72,
                      count: 12,
                      initial: _hour,
                      label: (i) => '${i == 0 ? 12 : i}',
                      onChanged: (i) => _hour = i,
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        ':',
                        textAlign: TextAlign.center,
                        style: style,
                      ),
                    ),
                    wheel(
                      width: 72,
                      count: 60 ~/ _minuteStep,
                      initial: _minute,
                      label: (i) =>
                          (i * _minuteStep).toString().padLeft(2, '0'),
                      onChanged: (i) => _minute = i,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: palette.cream,
                    side: BorderSide(color: palette.line, width: 1.5),
                    foregroundColor: palette.ink,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: () => Navigator.pop(context, _value),
                  child: const Text('확인'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
