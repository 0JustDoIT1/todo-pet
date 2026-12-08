import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_info.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/day_change_watcher.dart';
import '../../../core/ui/main_tab.dart';
import '../../account/ui/account_section.dart';
import '../../notifications/data/notification_service.dart';
import '../../notifications/domain/notification_rules.dart';
import '../data/backup_service.dart';
import '../data/data_reset_service.dart';
import '../data/settings_service.dart';
import '../domain/display_settings.dart';

/// 설정 (PRD 3.11): 알림(전체·할 일·습관 켜기와 시각), 화면(글씨 크기·테마), 계정·백업(PRD 3.17), 데이터(내보내기·가져오기·초기화), 정보(오픈소스 라이선스·그림 출처·버전).
/// 펫 교체·이름 변경은 상점 '펫' 탭으로 옮김(PRD 3.8).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(displaySettingsProvider).value;
    final service = ref.read(settingsServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        children: [
          ListTile(title: Text('알림', style: theme.textTheme.titleMedium)),
          const _PermissionTile(),
          const _AllNotificationsTile(),
          for (final kind in [
            NotificationKind.timed,
            ...NotificationKind.daily,
          ])
            _NotificationTile(kind),
          const Divider(height: 24),
          ListTile(title: Text('화면', style: theme.textTheme.titleMedium)),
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
          const Divider(height: 24),
          const AccountSection(),
          ListTile(title: Text('데이터', style: theme.textTheme.titleMedium)),
          ListTile(
            leading: const Icon(Icons.file_upload_outlined),
            title: const Text('데이터 내보내기'),
            onTap: () => _export(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('데이터 가져오기'),
            onTap: () => _import(context, ref),
          ),
          ListTile(
            leading: Icon(
              Icons.delete_forever_outlined,
              color: theme.colorScheme.error,
            ),
            title: Text(
              '데이터 초기화',
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _confirmReset(context, ref),
          ),
          const Divider(height: 24),
          ListTile(title: Text('정보', style: theme.textTheme.titleMedium)),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('오픈소스 라이선스'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: '투두펫',
              applicationVersion: appVersion,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.image_outlined),
            title: const Text('그림 출처'),
            onTap: () => _showAssetSources(context),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('버전'),
            trailing: Text(appVersion),
          ),
        ],
      ),
    );
  }

  /// 데이터 내보내기: 모든 데이터를 JSON 파일 하나로, 사용자가 고른 곳에 저장한다
  /// (PRD 3.11). 저장 창에서 취소하면 아무것도 하지 않는다.
  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final now = ref.read(nowProvider)();
    try {
      final text = await ref.read(backupServiceProvider).exportJson(now);
      final saved = await FilePicker.saveFile(
        fileName: BackupService.fileName(now),
        bytes: utf8.encode(text),
        mimeType: 'application/json',
      );
      if (saved == null) return;
      messenger.showSnackBar(const SnackBar(content: Text('데이터를 내보냈어요')));
    } catch (e) {
      debugPrint('데이터 내보내기 실패: ${e.runtimeType}');
      messenger.showSnackBar(
        const SnackBar(content: Text('내보내지 못했어요. 다시 시도해 주세요.')),
      );
    }
  }

  /// 데이터 가져오기: 파일을 골라 검사한 뒤 두 번 확인하고 지금 데이터를 통째로 바꾼다
  /// (PRD 3.11). 이 앱 파일이 아니거나 더 새 버전 앱 파일이면 확인 전에 거절한다.
  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    final service = ref.read(backupServiceProvider);

    final PlatformFile? file;
    try {
      file = await FilePicker.pickFile();
    } catch (e) {
      debugPrint('파일 고르기 실패: ${e.runtimeType}');
      say('파일을 열지 못했어요. 다시 시도해 주세요.');
      return;
    }
    if (file == null) return;

    final Backup backup;
    try {
      // 내보낸 파일은 몇 MB를 넘지 않는다. 엉뚱한 큰 파일은 읽지 않는다.
      if ((await file.length() ?? 0) > _maxBackupBytes) {
        throw const InvalidBackupFile();
      }
      backup = service.parse(utf8.decode(await file.readAsBytes()));
    } on AppException catch (e) {
      say(e.message);
      return;
    } on FormatException {
      // 글자 파일이 아님
      say(const InvalidBackupFile().message);
      return;
    } catch (e) {
      debugPrint('파일 읽기 실패: ${e.runtimeType}');
      say('파일을 열지 못했어요. 다시 시도해 주세요.');
      return;
    }

    if (!context.mounted) return;
    if (await _ask(
          context,
          '이 파일로 바꿀까요?',
          '지금 데이터가 모두 지워지고 파일에 있는 데이터로 바뀌어요.',
          '바꾸기',
        ) !=
        _Answer.yes) {
      return;
    }
    if (!context.mounted) return;
    if (await _ask(context, '정말 바꿀까요?', '지금 데이터는 되돌릴 수 없어요.', '모두 바꾸기') !=
        _Answer.yes) {
      return;
    }
    try {
      await service.restore(backup);
    } on AppException catch (e) {
      say(e.message);
      return;
    }
    ref.read(mainTabProvider.notifier).select(MainTab.home);
    // DB 연결을 새로 열어 화면마다 들고 있던 값을 모두 버린다.
    ref.invalidate(appDatabaseProvider);
    say('데이터를 가져왔어요');
  }

  /// 데이터 초기화: 두 번 확인한 뒤 모두 지우고 시작 화면부터 다시 (PRD 3.11).
  /// 첫 확인에서 먼저 내보내기를 권한다.
  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final first = await _ask(
      context,
      '모든 데이터를 지울까요?',
      '할일, 포인트, 펫, 아이템, 설정이 모두 지워지고 처음부터 시작해요. '
          '먼저 내보내 두면 나중에 가져와서 되살릴 수 있어요.',
      '지우기',
      extra: '내보내기',
    );
    if (!context.mounted) return;
    if (first == _Answer.extra) return _export(context, ref);
    if (first != _Answer.yes) return;
    if (await _ask(context, '정말 지울까요?', '지운 데이터는 되돌릴 수 없어요.', '모두 지우기') !=
        _Answer.yes) {
      return;
    }
    await ref.read(dataResetServiceProvider).resetAll();
    // 다시 시작하면 홈 탭부터
    ref.read(mainTabProvider.notifier).select(MainTab.home);
    // DB 연결을 새로 열어 화면마다 들고 있던 값을 모두 버린다. 온보딩 전 상태라
    // 앱이 시작 화면으로 돌아간다.
    ref.invalidate(appDatabaseProvider);
  }

  /// 확인 창: [취소] ([extra]) [action]. action은 되돌릴 수 없는 일이라 빨간 글씨.
  Future<_Answer> _ask(
    BuildContext context,
    String title,
    String body,
    String action, {
    String? extra,
  }) async =>
      await showDialog<_Answer>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, _Answer.cancel),
              child: const Text('취소'),
            ),
            if (extra != null)
              TextButton(
                onPressed: () => Navigator.pop(context, _Answer.extra),
                child: Text(extra),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context, _Answer.yes),
              child: Text(
                action,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
      ) ??
      _Answer.cancel;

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
    return ListTile(
      leading: Icon(
        p.notify ? Icons.alarm_off_outlined : Icons.notifications_off_outlined,
        color: Theme.of(context).colorScheme.error,
      ),
      title: Text(p.notify ? '알림이 늦게 올 수 있어요' : '휴대폰에서 알림이 꺼져 있어요'),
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
    return SwitchListTile(
      secondary: const Icon(Icons.notifications_outlined),
      title: const Text('알림 받기'),
      value: settings.anyOn,
      onChanged: ref.read(notificationServiceProvider).setAll,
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
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: kind == NotificationKind.timed
          ? null
          : () async {
              final minute = settings.minute(kind);
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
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

/// 가져올 파일 크기 상한 (내보낸 파일은 보통 수십 KB).
const _maxBackupBytes = 20 * 1024 * 1024;

enum _Answer { cancel, extra, yes }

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
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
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
    ),
  );
}
