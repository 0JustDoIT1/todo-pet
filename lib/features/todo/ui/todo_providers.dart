import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rewards/ui/reward_providers.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/day_change_watcher.dart';
import '../../../core/ui/main_tab.dart';
import '../../home_widget/data/home_widget_service.dart';
import '../../notifications/data/notification_service.dart';
import '../../pet/ui/pet_providers.dart';
import '../../points/data/point_service.dart';
import '../data/habit_service.dart';
import '../data/todo_service.dart';
import '../../../core/ui/app_toast.dart';
import '../../../core/ui/flying_points.dart';
import '../../../core/text/josa.dart';
import '../../pet/data/pet_service.dart';
import '../domain/categories.dart';

/// 오늘 목록. 날짜 넘김 처리가 끝난 뒤에 불러온다.
final todayTodosProvider = FutureProvider<List<TodayTodo>>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(todoServiceProvider).todayList();
});

/// 할일을 한 번이라도 만든 적이 있는지. 없으면 홈·할일 탭에서 첫 할일을 안내한다.
final hasAnyTodoProvider = FutureProvider<bool>(
  (ref) => ref.watch(todoServiceProvider).hasAnyTodo(),
);

/// 캘린더에서 고른 날짜 ('yyyy-MM-dd'). null이면 오늘.
class CalendarDateNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String date) => state = date;
}

final calendarDateProvider = NotifierProvider<CalendarDateNotifier, String?>(
  CalendarDateNotifier.new,
);

/// 캘린더에서 고른 날짜의 할일.
final dateTodosProvider = FutureProvider.family<List<TodayTodo>, String>((
  ref,
  date,
) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(todoServiceProvider).listForDate(date);
});

/// 완료 기록.
final completedHistoryProvider = FutureProvider<List<CompletedTodo>>(
  (ref) => ref.watch(todoServiceProvider).completedHistory(),
);

/// 습관 보기 (PRD F7).
final habitsProvider = FutureProvider<List<HabitSummary>>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(habitServiceProvider).habits();
});

/// 습관 상세의 한 달 (할일 id, 연, 월).
final habitMonthProvider =
    FutureProvider.family<HabitMonth, ({int todoId, int year, int month})>((
      ref,
      key,
    ) async {
      await ref.watch(dayRolloverProvider.future);
      return ref
          .watch(habitServiceProvider)
          .month(key.todoId, key.year, key.month);
    });

/// 출석 스트릭 "연속 N일" (PRD F8).
final attendanceStreakProvider = FutureProvider<int>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(habitServiceProvider).attendanceStreak();
});

/// 포인트 잔액.
final balanceProvider = FutureProvider<int>(
  (ref) => ref.watch(pointServiceProvider).balance(),
);

/// 할일 관련 동작을 실행하고, 결과 문구나 오류 문구를 SnackBar로 보여준 뒤 목록·잔액을 새로 고친다.
Future<void> runTodoAction(
  BuildContext context,
  WidgetRef ref,
  Future<String?> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  String? message;
  try {
    message = await action();
  } on AppException catch (e) {
    message = e.message;
  }
  ref.invalidate(todayTodosProvider);
  ref.invalidate(hasAnyTodoProvider);
  ref.invalidate(dateTodosProvider);
  ref.invalidate(completedHistoryProvider);
  ref.invalidate(habitsProvider);
  ref.invalidate(habitMonthProvider);
  ref.invalidate(attendanceStreakProvider);
  ref.invalidate(balanceProvider);
  // 할 일을 끝내면 함께하는 펫 애정도가 오른다 (PRD 3.3).
  ref.invalidate(activePetProvider);
  ref.invalidate(ownedPetsProvider);
  // 오늘 남은 할일·습관 완료가 바뀌었으니 알림 예약을 다시 짠다 (PRD 3.9).
  unawaited(ref.read(notificationServiceProvider).sync());
  // 홈 위젯의 오늘 완료 수·남은 할일도 바뀐다 (PRD 3.16).
  unawaited(ref.read(homeWidgetServiceProvider).sync());
  // 주간 목표·시작 미션·업적 (PRD 3.23·3.24). 알림은 홈으로 돌아올 때.
  unawaited(ref.read(rewardCheckProvider.notifier).check());
  if (message != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(appToast(message));
  }
}

/// 완료·취소·체크리스트 체크를 실행하고, 받은 포인트를 포인트 칩으로 날린다.
/// [action]은 지급(양수)·차감(음수)한 포인트를 돌려주고, 포인트 변화가 없으면 null.
/// 앱에서 처음 포인트를 받은 순간이면 보상 안내를 한 번 띄운다 (PRD F6).
/// [categoryId]는 이번에 끝날 수 있는 할일의 카테고리: 함께하는 펫이 좋아하는 할 일을
/// 처음 끝내면 알려 준다 (PRD 3.12).
Future<void> runCompletion(
  BuildContext context,
  WidgetRef ref,
  Future<int?> Function() action, {
  String? categoryId,
}) async {
  // 받은 포인트는 이 줄에서 포인트 칩으로 날아가고(칩 숫자가 세어짐), 뺀 포인트는 칩 숫자로만
  // 보인다. 하루 상한에 걸렸을 때만 글로 알린다.
  final box = context.findRenderObject() as RenderBox?;
  final from = box != null && box.hasSize
      ? box.localToGlobal(Offset(40, box.size.height / 2))
      : null;
  final isFirst = !await ref.read(pointServiceProvider).hasHistory();
  int? amount;
  if (!context.mounted) return;
  await runTodoAction(context, ref, () async {
    amount = await action();
    return amount == 0 ? pointMessage(0) : null;
  });
  final gained = amount ?? 0;
  if (gained > 0 && from != null && context.mounted) {
    flyPoints(context, amount: gained, from: from);
  }
  // 할일이 끝났으면(포인트가 0 이상) 좋아하는 할 일인지 본다.
  final done = amount != null && amount! >= 0;
  if (done && categoryId != null && context.mounted) {
    await _noteFavoriteCategory(context, ref, categoryId);
  }
  if (isFirst && (amount ?? 0) > 0 && context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('첫 포인트를 받았어요!'),
        content: const Text(
          '할일을 끝낼 때마다 포인트가 쌓여요.\n'
          '홈에서 포인트로 먹이를 사 줄 수 있어요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('나중에'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(mainTabProvider.notifier).select(MainTab.home);
            },
            child: const Text('홈으로 가기'),
          ),
        ],
      ),
    );
  }
}

/// 좋아하는 할 일을 처음 끝냈으면 알려 준다 (PRD 3.12, 일기에도 한 줄).
Future<void> _noteFavoriteCategory(
  BuildContext context,
  WidgetRef ref,
  String categoryId,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final favorite = await ref.read(petServiceProvider).favoriteCategoryDone([
    categoryId,
  ]);
  if (favorite == null || !favorite.discovered) return;
  ref.invalidate(activePetProvider);
  ref.invalidate(ownedPetsProvider);
  final category = categoryById(favorite.categoryId)?.name ?? '';
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      appToast(
        '${Josa.topic(favorite.petName)} $category 할 일을 정말 좋아해요!',
        kind: ToastKind.done,
      ),
    );
}

/// 지급·차감 포인트 문구.
String pointMessage(int amount) => switch (amount) {
  > 0 => '+${amount}P',
  < 0 => '${amount}P',
  _ => '오늘 받을 수 있는 포인트를 다 받았어요',
};
