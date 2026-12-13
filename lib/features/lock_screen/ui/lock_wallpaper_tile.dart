import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/decor.dart';
import '../data/lock_wallpaper_service.dart';
import 'lock_wallpaper_painter.dart';
import 'lock_wallpaper_watcher.dart';

/// 설정 '화면'의 잠금화면 꾸미기 줄 (PRD 3.19, Android). 켤 때 미리 보기를 보여 주고 확인을 받는다.
class LockWallpaperTile extends ConsumerStatefulWidget {
  const LockWallpaperTile({super.key});

  @override
  ConsumerState<LockWallpaperTile> createState() => _LockWallpaperTileState();
}

class _LockWallpaperTileState extends ConsumerState<LockWallpaperTile> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(lockWallpaperServiceProvider);
    if (!service.supported) return const SizedBox.shrink();
    final on = ref.watch(lockWallpaperEnabledProvider).value ?? false;
    return MenuRow(
      icon: Icons.lock_outline,
      title: '잠금화면 꾸미기',
      trailing: Switch(
        value: on,
        onChanged: _busy ? null : (v) => v ? _turnOn() : _turnOff(),
      ),
    );
  }

  Future<void> _turnOn() async {
    final service = ref.read(lockWallpaperServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    final (w, h) = screenPixels(context);
    setState(() => _busy = true);
    try {
      final art = await service.art();
      if (art == null || !mounted) return;
      final preview = await renderLockWallpaper(art, w, h);
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('잠금화면 꾸미기'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  preview,
                  height: 280,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '지금 방과 펫으로 잠금화면 배경을 바꿔요. 방이나 펫을 바꾸면 잠금화면도 따라 바뀌어요.\n'
                '지금 잠금화면 배경은 따로 저장해 두지 않아서, 나중에 끄더라도 '
                '원래 배경은 휴대폰 설정에서 다시 골라야 해요.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('바꾸기'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final result = await service.enable(w, h);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result == LockWallpaperResult.applied
                ? '잠금화면을 꾸몄어요'
                : '잠금화면 배경을 바꾸지 못했어요',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _turnOff() async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(lockWallpaperServiceProvider).disable();
    messenger.showSnackBar(
      const SnackBar(content: Text('잠금화면은 그대로 두고 더 바꾸지 않아요')),
    );
  }
}
