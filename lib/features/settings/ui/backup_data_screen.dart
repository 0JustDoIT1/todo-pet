import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/now_provider.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../../core/ui/main_tab.dart';
import '../../account/ui/account_section.dart';
import '../data/backup_service.dart';
import '../data/data_reset_service.dart';

/// 설정 > 백업·데이터 (PRD 3.11, 3.17): 클라우드 백업(로그인·지금 백업·되살리기),
/// 파일(내보내기·가져오기), 계정(로그아웃·계정 삭제), 맨 아래 데이터 초기화.
class BackupDataScreen extends ConsumerWidget {
  const BackupDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('백업·데이터')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const CloudBackupGroup(),
          const MenuTitle('파일'),
          const SizedBox(height: 10),
          GroupCard(
            children: [
              MenuRow(
                icon: Icons.file_upload_outlined,
                title: '파일로 내보내기',
                onTap: () => _export(context, ref),
              ),
              MenuRow(
                icon: Icons.file_download_outlined,
                title: '파일에서 가져오기',
                onTap: () => _import(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const AccountGroup(),
          const SizedBox(height: 8),
          GroupCard(
            color: palette.pinkSoft,
            border: palette.pink.withValues(alpha: 0.4),
            children: [
              MenuRow(
                icon: Icons.delete_forever_outlined,
                title: '데이터 초기화',
                danger: true,
                onTap: () => _confirmReset(context, ref),
              ),
            ],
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
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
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
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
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
}

/// 가져올 파일 크기 상한 (내보낸 파일은 보통 수십 KB).
const _maxBackupBytes = 20 * 1024 * 1024;

enum _Answer { cancel, extra, yes }
