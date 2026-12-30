import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/main_tab.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../settings/data/backup_service.dart';
import '../data/cloud_backup_service.dart';
import '../data/cloud_gateway.dart';
import '../../../core/ui/app_toast.dart';

/// 이 기기에서 마지막으로 백업·되살리기를 한 시각 (설정 '지금 백업' 줄).
final lastCloudBackupProvider = FutureProvider<DateTime?>(
  (ref) => ref.watch(cloudBackupServiceProvider).lastBackupAt(),
);

/// '백업·데이터' 화면의 클라우드 백업 묶음 (PRD 3.17): 로그인 전에는 Google 로그인,
/// 로그인하면 계정·지금 백업·백업에서 되살리기. Firebase를 쓸 수 없으면 그리지 않는다.
class CloudBackupGroup extends ConsumerWidget {
  const CloudBackupGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(cloudAvailableProvider)) return const SizedBox.shrink();
    final user = ref.watch(cloudUserProvider).value;
    final last = ref.watch(lastCloudBackupProvider).value;

    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        const MenuTitle('클라우드 백업'),
        if (user == null)
          GroupCard(
            children: [
              MenuRow(
                icon: Icons.login,
                title: 'Google로 로그인',
                subtitle: '휴대폰을 바꿔도 데이터를 되살릴 수 있어요',
                onTap: () => signInFlow(context, ref),
              ),
            ],
          )
        else ...[
          // 계정: 연두 바탕 상자, 이메일은 가운데를 가려서 보여준다
          GroupCard(
            color: palette.sageSoft,
            border: palette.sage.withValues(alpha: 0.5),
            children: [
              MenuRow(
                icon: Icons.account_circle_outlined,
                title: maskEmail(user.email) ?? 'Google 계정',
                chevron: false,
              ),
            ],
          ),
          GroupCard(
            children: [
              MenuRow(
                icon: Icons.cloud_upload_outlined,
                title: '지금 백업',
                value: last == null ? '아직 없음' : backupTimeLabel(last),
                onTap: () => _backupNow(context, ref),
              ),
              MenuRow(
                icon: Icons.cloud_download_outlined,
                title: '백업에서 되살리기',
                onTap: () => _restore(context, ref),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}

/// '백업·데이터' 화면의 계정 묶음: 로그아웃·계정 삭제. 로그인했을 때만 그린다.
class AccountGroup extends ConsumerWidget {
  const AccountGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(cloudAvailableProvider)) return const SizedBox.shrink();
    if (ref.watch(cloudUserProvider).value == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        const MenuTitle('계정'),
        GroupCard(
          children: [
            MenuRow(
              icon: Icons.logout,
              title: '로그아웃',
              onTap: () => _signOut(context, ref),
            ),
            MenuRow(
              icon: Icons.person_remove_outlined,
              title: '계정 삭제',
              danger: true,
              onTap: () => _deleteAccount(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// 설정 첫 화면 '백업·데이터' 줄의 요약: 로그인했으면 '이메일 · 12월 8일 백업'.
final backupSummaryProvider = Provider<String?>((ref) {
  if (!ref.watch(cloudAvailableProvider)) return null;
  final user = ref.watch(cloudUserProvider).value;
  if (user == null) return null;
  final last = ref.watch(lastCloudBackupProvider).value;
  final when = last == null ? '백업 전' : '${last.month}월 ${last.day}일 백업';
  return '${maskEmail(user.email) ?? 'Google 계정'} · $when';
});

/// 이메일 가운데를 가린다: 'hbc3869@gmail.com' → 'hbc***@gmail.com'.
String? maskEmail(String? email) {
  if (email == null) return null;
  final at = email.indexOf('@');
  if (at <= 0) return email;
  final name = email.substring(0, at);
  final shown = name.length <= 3 ? name.substring(0, 1) : name.substring(0, 3);
  return '$shown***${email.substring(at)}';
}

/// 백업 시각 → '12월 8일 21:40'.
String backupTimeLabel(DateTime t) =>
    '${t.month}월 ${t.day}일 ${t.hour}:${t.minute.toString().padLeft(2, '0')}';

/// Google 로그인 (설정·홈 안내 공용). 서버에 백업이 있으면 되살릴지 묻고, 없으면 바로 백업한다.
/// '나중에'를 고르면 아무것도 올리지 않는다(이 기기는 백업 전이라 자동 백업도 하지 않음).
Future<void> signInFlow(BuildContext context, WidgetRef ref) async {
  final service = ref.read(cloudBackupServiceProvider);
  final result = await _run(context, service.signIn);
  if (result == null || !context.mounted) return;
  ref.invalidate(lastCloudBackupProvider);
  final remote = result.value;
  if (remote == null) return;
  if (remote.remote == null) {
    if (await _run(context, service.backupNow) == null) return;
    ref.invalidate(lastCloudBackupProvider);
    if (context.mounted) _say(context, '로그인했어요. 지금 데이터를 백업했어요');
    return;
  }

  final answer = await _askBackupChoice(context, remote.remote!.createdAt);
  if (!context.mounted) return;
  switch (answer) {
    case _Answer.yes:
      await _restoreFrom(context, ref, remote.remote!, askFirst: false);
    case _Answer.extra:
      await _backupNow(context, ref, existing: remote.remote);
    case _Answer.cancel:
      _say(context, '로그인했어요. 백업은 설정에서 할 수 있어요');
  }
}

/// 지금 백업. 이 기기가 아직 백업한 적 없는데 서버에 백업이 있으면 덮어쓸지 먼저 묻는다.
Future<void> _backupNow(
  BuildContext context,
  WidgetRef ref, {
  RemoteBackup? existing,
}) async {
  final service = ref.read(cloudBackupServiceProvider);
  var remote = existing;
  if (remote == null && await service.lastBackupAt() == null) {
    if (!context.mounted) return;
    final fetched = await _run(context, service.remote);
    if (fetched == null) return;
    remote = fetched.value;
  }
  if (remote != null) {
    if (!context.mounted) return;
    if (await _ask(
          context,
          '서버 백업을 바꿀까요?',
          '${backupTimeLabel(remote.createdAt)}에 만든 백업이 지금 이 기기 데이터로 바뀌어요.',
          '바꾸기',
        ) !=
        _Answer.yes) {
      return;
    }
  }
  if (!context.mounted) return;
  if (await _run(context, service.backupNow) == null) return;
  ref.invalidate(lastCloudBackupProvider);
  if (context.mounted) _say(context, '백업했어요');
}

/// 백업에서 되살리기 (설정).
Future<void> _restore(BuildContext context, WidgetRef ref) async {
  final service = ref.read(cloudBackupServiceProvider);
  final fetched = await _run(context, service.remote);
  if (fetched == null || !context.mounted) return;
  final remote = fetched.value;
  if (remote == null) {
    _say(context, const NoCloudBackup().message);
    return;
  }
  await _restoreFrom(context, ref, remote, askFirst: true);
}

/// 서버 백업으로 지금 데이터를 통째로 바꾼다. 두 번 확인한다
/// (로그인 직후 '되살리기'를 고른 경우는 그 질문이 첫 확인이라 [askFirst]가 false).
Future<void> _restoreFrom(
  BuildContext context,
  WidgetRef ref,
  RemoteBackup remote, {
  required bool askFirst,
}) async {
  final service = ref.read(cloudBackupServiceProvider);
  final Backup backup;
  try {
    backup = service.parse(remote);
  } on AppException catch (e) {
    _say(context, e.message);
    return;
  }
  if (askFirst) {
    if (await _ask(
          context,
          '백업으로 되살릴까요?',
          '지금 데이터가 모두 지워지고 '
              '${backupTimeLabel(remote.createdAt)} 백업으로 바뀌어요.',
          '되살리기',
        ) !=
        _Answer.yes) {
      return;
    }
    if (!context.mounted) return;
  }
  if (await _ask(context, '정말 바꿀까요?', '지금 데이터는 되돌릴 수 없어요.', '모두 바꾸기') !=
      _Answer.yes) {
    return;
  }
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final done = await _run(context, () => service.restore(backup));
  if (done == null) return;
  // '백업·데이터' 화면에서 되살렸으면 첫 화면으로 돌아간다.
  navigator.popUntil((route) => route.isFirst);
  ref.read(mainTabProvider.notifier).select(MainTab.home);
  // DB 연결을 새로 열어 화면마다 들고 있던 값을 모두 버린다.
  ref.invalidate(appDatabaseProvider);
  messenger.showSnackBar(appToast('백업에서 되살렸어요'));
}

Future<void> _signOut(BuildContext context, WidgetRef ref) async {
  if (await _ask(
        context,
        '로그아웃할까요?',
        '이 기기 데이터는 그대로 남아요. 로그아웃하면 자동 백업을 하지 않아요.',
        '로그아웃',
      ) !=
      _Answer.yes) {
    return;
  }
  if (!context.mounted) return;
  if (await _run(context, ref.read(cloudBackupServiceProvider).signOut) ==
      null) {
    return;
  }
  ref.invalidate(lastCloudBackupProvider);
}

Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
  if (await _ask(
        context,
        '계정을 삭제할까요?',
        '서버에 있는 백업도 함께 지워지고 되돌릴 수 없어요. 이 기기 데이터는 그대로 남아요.',
        '삭제',
      ) !=
      _Answer.yes) {
    return;
  }
  if (!context.mounted) return;
  if (await _run(context, ref.read(cloudBackupServiceProvider).deleteAccount) ==
      null) {
    return;
  }
  ref.invalidate(lastCloudBackupProvider);
  if (context.mounted) _say(context, '계정을 삭제했어요');
}

/// 서버와 주고받는 동안 로딩 창을 띄운다. 실패하면 안내하고 null,
/// 성공하면 결과를 상자에 담아 돌려준다(결과 자체가 null일 수 있어서).
Future<({T value})?> _run<T>(
  BuildContext context,
  Future<T> Function() task,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  try {
    final value = await task();
    navigator.pop();
    return (value: value);
  } on AppException catch (e) {
    navigator.pop();
    messenger.showSnackBar(appToast(e.message, kind: ToastKind.error));
  } catch (e) {
    navigator.pop();
    debugPrint('계정·백업 실패: ${e.runtimeType}');
    messenger.showSnackBar(
      appToast(const CloudRequestFailed().message, kind: ToastKind.error),
    );
  }
  return null;
}

/// 로그인했는데 서버에 백업이 있을 때: 큰 버튼 두 개(되살리기 / 이 기기 데이터로 백업)를
/// 세로로 놓고, '나중에'는 아래 오른쪽에 둔다.
Future<_Answer> _askBackupChoice(
  BuildContext context,
  DateTime createdAt,
) async =>
    await showDialog<_Answer>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('백업이 있어요'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${backupTimeLabel(createdAt)}에 만든 백업이 있어요.'),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(context, _Answer.yes),
              child: const Text('백업으로 되살리기'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, _Answer.extra),
              child: const Text('이 기기 데이터로 백업'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _Answer.cancel),
            child: const Text('나중에'),
          ),
        ],
      ),
    ) ??
    _Answer.cancel;

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(appToast(text));

enum _Answer { cancel, extra, yes }

/// 확인 창: [cancel] ([extra]) [action].
Future<_Answer> _ask(
  BuildContext context,
  String title,
  String body,
  String action, {
  String? extra,
  String cancel = '취소',
}) async =>
    await showDialog<_Answer>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _Answer.cancel),
            child: Text(cancel),
          ),
          if (extra != null)
            TextButton(
              onPressed: () => Navigator.pop(context, _Answer.extra),
              child: Text(extra),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, _Answer.yes),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    _Answer.cancel;
