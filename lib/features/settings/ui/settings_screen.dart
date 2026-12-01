import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 설정 (PRD 7장): 오픈소스 라이선스·그림 출처. 펫 교체·이름 변경은 상점 '펫' 탭으로 옮김(PRD 3.8).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        children: [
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

  /// 그림 출처. ASSETS.md와 같은 내용을 유지한다.
  void _showAssetSources(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('그림 출처'),
      content: const Text(
        '펫·먹이 그림과 앱 아이콘은 ChatGPT 이미지 생성(OpenAI)으로 만들고 '
        '크기와 투명 배경을 다듬어 넣었어요 (2026년 11월).',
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
