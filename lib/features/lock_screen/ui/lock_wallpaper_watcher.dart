import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/database_provider.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/ui/pet_providers.dart';
import '../../shop/ui/shop_providers.dart';
import '../data/lock_wallpaper_service.dart';
import '../data/wallpaper_bridge.dart';
import 'lock_wallpaper_painter.dart';

final lockWallpaperServiceProvider = Provider<LockWallpaperService>(
  (ref) => LockWallpaperService(
    ref.watch(appDatabaseProvider),
    ref.watch(petServiceProvider),
    ref.watch(wallpaperBridgeProvider),
    renderLockWallpaper,
  ),
);

/// 잠금화면 꾸미기 켜짐.
final lockWallpaperEnabledProvider = StreamProvider<bool>(
  (ref) => ref.watch(lockWallpaperServiceProvider).watchEnabled(),
);

/// 휴대폰 화면 크기(픽셀). 잠금화면 그림을 이 크기로 만든다.
(int, int) screenPixels(BuildContext context) {
  final size = View.of(context).physicalSize;
  return (size.width.round(), size.height.round());
}

/// 잠금화면 꾸미기를 켜 두면, 앱을 열 때와 방 배경·함께하는 펫(단계·색상 포함)이 바뀔 때
/// 잠금화면을 다시 맞춘다 (PRD 3.19). 그림이 그대로면 다시 적용하지 않는다.
class LockWallpaperWatcher extends ConsumerStatefulWidget {
  const LockWallpaperWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockWallpaperWatcher> createState() =>
      _LockWallpaperWatcherState();
}

class _LockWallpaperWatcherState extends ConsumerState<LockWallpaperWatcher> {
  /// 한 번에 하나씩 맞춘다 (겹쳐 그리지 않게).
  Future<void> _running = Future.value();

  void _sync() {
    if (!mounted) return;
    final (w, h) = screenPixels(context);
    final service = ref.read(lockWallpaperServiceProvider);
    if (!service.supported) return;
    _running = _running.then((_) => service.sync(w, h)).then((_) {});
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activePetProvider, (_, next) {
      if (next.hasValue) _sync();
    });
    ref.listen(equippedBackgroundProvider, (_, next) {
      if (next.hasValue) _sync();
    });
    return widget.child;
  }
}
