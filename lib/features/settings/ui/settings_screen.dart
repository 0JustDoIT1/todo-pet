import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_info.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/day_change_watcher.dart';
import '../../../core/ui/decor.dart';
import '../../../core/ui/time_wheel_sheet.dart';
import '../../account/ui/account_section.dart';
import '../../lock_screen/ui/lock_wallpaper_tile.dart';
import 'backup_data_screen.dart';
import '../../notifications/data/notification_service.dart';
import '../../notifications/domain/notification_rules.dart';
import '../../store/ui/point_shop_tab.dart';
import '../data/settings_service.dart';
import '../domain/display_settings.dart';

/// 설정 (PRD 3.11): 알림(전체·할 일·습관 켜기와 시각), 화면(글씨 크기·테마·잠금화면 꾸미기 PRD 3.19), 백업·데이터(하위 화면: 클라우드 백업·파일·계정·초기화, PRD 3.11·3.17), 정보(오픈소스 라이선스·그림 출처·버전).
/// 펫 교체·이름 변경은 상점 '펫' 탭으로 옮김(PRD 3.8).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(displaySettingsProvider).value;
    final service = ref.read(settingsServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const MenuTitle('알림'),
          const SizedBox(height: 10),
          const _PermissionTile(),
          GroupCard(
            children: [
              const _AllNotificationsTile(),
              for (final kind in [
                NotificationKind.timed,
                ...NotificationKind.daily,
                NotificationKind.pet,
              ])
                _NotificationTile(kind),
            ],
          ),
          const SizedBox(height: 18),
          const MenuTitle('화면'),
          const SizedBox(height: 10),
          GroupCard(
            children: [
              _Choice<TextSizeSetting>(
                icon: Icons.format_size,
                title: '글씨 크기',
                values: TextSizeSetting.values,
                label: (v) => v.label,
                selected: settings?.textSize ?? TextSizeSetting.normal,
                onChanged: service.setTextSize,
              ),
              _Choice<ThemeSetting>(
                icon: Icons.contrast,
                title: '화면 테마',
                values: ThemeSetting.values,
                label: (v) => switch (v) {
                  ThemeSetting.system => '휴대폰 따름',
                  _ => v.label,
                },
                selected: settings?.theme ?? ThemeSetting.system,
                onChanged: service.setTheme,
              ),
              const LockWallpaperTile(),
            ],
          ),
          const SizedBox(height: 18),
          const MenuTitle('데이터'),
          const SizedBox(height: 10),
          GroupCard(
            children: [
              MenuRow(
                icon: Icons.backup_outlined,
                title: '백업·데이터',
                subtitle: ref.watch(backupSummaryProvider),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BackupDataScreen(),
                  ),
                ),
              ),
              // 광고 제거·못 받은 포인트 되살리기 (PRD 3.20)
              MenuRow(
                icon: Icons.restore,
                title: '구매 복원',
                onTap: () => restorePurchases(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const MenuTitle('정보'),
          const SizedBox(height: 10),
          GroupCard(
            children: [
              MenuRow(
                icon: Icons.description_outlined,
                title: '오픈소스 라이선스',
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: '투두펫',
                  applicationVersion: appVersion,
                ),
              ),
              MenuRow(
                icon: Icons.image_outlined,
                title: '그림 출처',
                onTap: () => _showAssetSources(context),
              ),
              const MenuRow(
                icon: Icons.info_outline,
                title: '버전',
                value: appVersion,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 그림 출처. ASSETS.md와 같은 내용을 유지한다.
  void _showAssetSources(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('그림 출처'),
      content: const Text(
        '펫·먹이·감정 아이콘·소품·배경 그림과 앱 아이콘은 ChatGPT 이미지 생성(OpenAI)으로 '
        '만들고 크기와 투명 배경을 다듬어 넣었어요 (2026년 11~12월). '
        '제목 글꼴은 Jua(우아한형제들, SIL Open Font License)예요.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('닫기'),
        ),
      ],
    ),
  );
}

/// 휴대폰 알림 허용 상태. 앱으로 돌아올 때마다(설정 화면에서 돌아올 때 포함) 다시 확인한다.
final _notificationPermissionProvider =
    FutureProvider<({bool notify, bool exact})>((ref) async {
      await ref.watch(dayRolloverProvider.future);
      final service = ref.watch(notificationServiceProvider);
      return (
        notify: await service.isPermitted(),
        exact: await service.canScheduleExact(),
      );
    });

/// 알림이 꺼져 있거나 정한 시각에 오지 않을 수 있을 때만 보이는 줄 (PRD 3.9).
class _PermissionTile extends ConsumerWidget {
  const _PermissionTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(_notificationPermissionProvider).value;
    if (p == null || (p.notify && p.exact)) return const SizedBox.shrink();
    final service = ref.read(notificationServiceProvider);
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GroupCard(
        color: palette.pinkSoft,
        border: palette.pink.withValues(alpha: 0.4),
        children: [
          MenuRow(
            icon: p.notify
                ? Icons.alarm_off_outlined
                : Icons.notifications_off_outlined,
            iconColor: Theme.of(context).colorScheme.error,
            title: p.notify ? '알림이 늦게 올 수 있어요' : '휴대폰에서 알림이 꺼져 있어요',
            trailing: TextButton(
              onPressed: () async {
                if (!p.notify) {
                  // 이미 거절해 휴대폰이 더 묻지 않으면 이 앱 알림 설정 화면을 연다.
                  if (!await service.requestPermission()) {
                    await service.openSettings();
                  }
                } else {
                  await service.requestExactPermission();
                }
                ref.invalidate(_notificationPermissionProvider);
              },
              child: const Text('허용하기'),
            ),
          ),
        ],
      ),
    );
  }
}

/// 전체 '알림 받기'. 끄면 할 일 시각·남은 할 일·습관 알림이 모두 꺼지고, 켜면 모두 켜진다.
class _AllNotificationsTile extends ConsumerWidget {
  const _AllNotificationsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(notificationSettingsProvider).value ??
        const NotificationSettings();
    return MenuRow(
      icon: Icons.notifications_outlined,
      title: '알림 받기',
      trailing: Switch(
        value: settings.anyOn,
        onChanged: ref.read(notificationServiceProvider).setAll,
      ),
    );
  }
}

/// 알림 한 종류: 켜기·끄기. 하루 한 번 알림은 줄을 누르면 시각을 고른다
/// (설명 줄 없이 이름만, 2026-12-08). 시각 알림은 할일마다 시각을 정해 켜기·끄기만.
class _NotificationTile extends ConsumerWidget {
  const _NotificationTile(this.kind);

  final NotificationKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(notificationSettingsProvider).value ??
        const NotificationSettings();
    final service = ref.read(notificationServiceProvider);
    final on = settings.enabled(kind);
    final (icon, title) = switch (kind) {
      NotificationKind.timed => (Icons.alarm, '할 일 시각 알림'),
      NotificationKind.todo => (Icons.checklist_rounded, '남은 할 일 알림'),
      NotificationKind.habit => (Icons.local_fire_department_outlined, '습관 알림'),
      NotificationKind.pet => (Icons.pets, '펫 알림'),
    };
    return MenuRow(
      icon: icon,
      title: title,
      onTap: kind == NotificationKind.timed || kind == NotificationKind.pet
          ? null
          : () async {
              final minute = settings.minute(kind);
              final picked = await showTimeWheel(
                context,
                title: title,
                initial: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
              );
              if (picked == null) return;
              await service.setMinute(kind, picked.hour * 60 + picked.minute);
              if (!on) await service.setEnabled(kind, true);
            },
      trailing: Switch(
        value: on,
        onChanged: (v) => service.setEnabled(kind, v),
      ),
    );
  }
}

/// 설정 한 줄: 제목 아래에 고르는 버튼들.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.values,
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final List<T> values;
  final String Function(T) label;
  final T selected;
  final Future<void> Function(T) onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Row(
          spacing: 14,
          children: [
            Icon(icon, color: context.palette.ink),
            Text(title, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<T>(
            showSelectedIcon: false,
            segments: [
              for (final v in values)
                ButtonSegment(value: v, label: Text(label(v))),
            ],
            selected: {selected},
            onSelectionChanged: (s) => onChanged(s.single),
          ),
        ),
      ],
    ),
  );
}
