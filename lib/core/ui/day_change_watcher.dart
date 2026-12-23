import '../../features/shop/data/item_service.dart';
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/data/cloud_backup_service.dart';
import '../../features/home_widget/data/home_widget_service.dart';
import '../../features/notifications/data/notification_service.dart';
import '../../features/todo/data/day_rollover_service.dart';
import '../date/now_provider.dart';

/// 날짜 넘김 처리 결과. 이 Provider를 다시 계산하면 처리가 한 번 더 돈다.
/// 날짜에 따라 달라지는 목록 Provider는 이것을 watch한다.
final dayRolloverProvider = FutureProvider<void>((ref) async {
  await ref.watch(dayRolloverServiceProvider).run();
  // 뺀 액세서리를 돌려준다 (2026-12-23). 돌려줄 게 없으면 아무것도 하지 않는다.
  await ref.watch(itemServiceProvider).refundAccessories();
});

/// 날짜 넘김 처리 뒤 알림 7일치 예약을 다시 짠다 (PRD 3.9). 앱을 열 때·자정·DB를 새로 열 때
/// (가져오기·초기화) 다시 계산된다.
final notificationSyncProvider = FutureProvider<void>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  await ref.watch(notificationServiceProvider).sync();
});

/// 날짜 넘김 처리 뒤 홈 위젯 내용을 맞춘다 (PRD 3.16). 다시 계산되는 때는 알림과 같다.
final homeWidgetSyncProvider = FutureProvider<void>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  await ref.watch(homeWidgetServiceProvider).sync();
});

/// 날짜 넘김 처리 뒤 처음 쓴 날을 채우고, 로그인해 있으면 하루 한 번 자동 백업한다 (PRD 3.17).
/// 다시 계산되는 때는 알림과 같다.
final cloudAutoBackupProvider = FutureProvider<void>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  final cloud = ref.watch(cloudBackupServiceProvider);
  await cloud.markFirstUse();
  await cloud.autoBackupIfDue();
});

/// 앱을 다시 열 때와 켜 둔 채 자정을 넘길 때 날짜 넘김을 다시 처리하고 알림 예약·홈 위젯을
/// 맞춘다 (PRD 3.4, 3.9, 3.16). 앱에서 나갈 때도 홈 위젯을 맞추고(펫 이름·단계·색상이나
/// 함께하는 펫이 바뀌었을 수 있어서), 오늘 자동 백업을 아직 안 했으면 한다 (PRD 3.17).
class DayChangeWatcher extends ConsumerStatefulWidget {
  const DayChangeWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DayChangeWatcher> createState() => _DayChangeWatcherState();
}

class _DayChangeWatcherState extends ConsumerState<DayChangeWatcher> {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _refresh,
      onHide: () {
        unawaited(ref.read(homeWidgetServiceProvider).sync());
        // 먹이를 줬거나 펫을 바꿨으면 펫 알림 시각이 바뀐다 (PRD 3.9).
        unawaited(ref.read(notificationServiceProvider).sync());
        unawaited(ref.read(cloudBackupServiceProvider).autoBackupIfDue());
      },
    );
    _scheduleMidnight();
  }

  void _refresh() {
    ref.invalidate(dayRolloverProvider);
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = ref.read(nowProvider)();
    final next = DateTime(now.year, now.month, now.day + 1);
    // 자정 직후에 처리되도록 1초 여유를 둔다.
    _midnight = Timer(
      next.difference(now) + const Duration(seconds: 1),
      _refresh,
    );
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(notificationSyncProvider);
    ref.watch(homeWidgetSyncProvider);
    ref.watch(cloudAutoBackupProvider);
    return widget.child;
  }
}
