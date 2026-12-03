import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/database_provider.dart';
import '../../../core/ui/main_tab.dart';
import '../data/data_reset_service.dart';
import '../data/settings_service.dart';
import '../domain/display_settings.dart';

/// 설정 (PRD 3.11): 화면(글씨 크기·테마), 데이터(초기화), 정보(오픈소스 라이선스·그림 출처).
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
          ListTile(title: Text('데이터', style: theme.textTheme.titleMedium)),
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
            onTap: () =>
                showLicensePage(context: context, applicationName: '투두펫'),
          ),
          ListTile(
            leading: const Icon(Icons.image_outlined),
            title: const Text('그림 출처'),
            onTap: () => _showAssetSources(context),
          ),
        ],
      ),
    );
  }

  /// 데이터 초기화: 두 번 확인한 뒤 모두 지우고 시작 화면부터 다시 (PRD 3.11).
  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    Future<bool> ask(String title, String body, String action) async =>
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('취소'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  action,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (!await ask(
      '모든 데이터를 지울까요?',
      '할일, 포인트, 펫, 아이템, 설정이 모두 지워지고 처음부터 시작해요.',
      '지우기',
    )) {
      return;
    }
    if (!context.mounted) return;
    if (!await ask('정말 지울까요?', '지운 데이터는 되돌릴 수 없어요.', '모두 지우기')) {
      return;
    }
    await ref.read(dataResetServiceProvider).resetAll();
    // 다시 시작하면 홈 탭부터
    ref.read(mainTabProvider.notifier).select(MainTab.home);
    // DB 연결을 새로 열어 화면마다 들고 있던 값을 모두 버린다. 온보딩 전 상태라
    // 앱이 시작 화면으로 돌아간다.
    ref.invalidate(appDatabaseProvider);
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
