import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/ui/main_tab.dart';
import '../../todo/ui/todo_screen.dart';
import '../data/widget_bridge.dart';
import '../domain/widget_links.dart';

/// 홈 위젯 '+ 할 일' 버튼으로 앱이 열리면 할일 탭으로 옮기고 등록 창을 띄운다 (PRD 3.16).
/// 앱이 꺼져 있다가 열린 경우와 켜져 있다가 다시 앞으로 나온 경우 모두 받는다.
class WidgetLaunchListener extends ConsumerStatefulWidget {
  const WidgetLaunchListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<WidgetLaunchListener> createState() =>
      _WidgetLaunchListenerState();
}

class _WidgetLaunchListenerState extends ConsumerState<WidgetLaunchListener> {
  StreamSubscription<Uri?>? _clicks;

  @override
  void initState() {
    super.initState();
    if (!ref.read(widgetBridgeProvider).supported) return;
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_handle).ignore();
    _clicks = HomeWidget.widgetClicked.listen(_handle);
  }

  @override
  void dispose() {
    _clicks?.cancel();
    super.dispose();
  }

  void _handle(Uri? uri) {
    if (!WidgetLinks.isAddTodo(uri) || !mounted) return;
    ref.read(mainTabProvider.notifier).select(MainTab.todo);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      addTodo(context, ref, dateKey(ref.read(nowProvider)()));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
