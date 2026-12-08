import 'dart:io';

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// 켤 때 DB를 열지 못했을 때(업데이트 뒤 DB 변환 실패, 저장 공간 부족 등) 보여 주는 화면.
/// 저장된 파일은 그대로라 앱을 지우지 말라고 안내하고, 다시 시도할 수 있게 한다.
/// 오류 내용은 보여 주지 않고, 문의받을 때 구분할 수 있게 짧은 코드만 보여 준다([errorCode]).
class StartErrorView extends StatelessWidget {
  const StartErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                Icon(Icons.pets, size: 56, color: context.palette.pink),
                Text(
                  '데이터를 불러오지 못했어요',
                  style: text.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                Text(
                  '기록은 그대로 있어요.\n앱을 지우지 말고 다시 시도해 주세요.',
                  style: text.bodyMedium?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                  textAlign: TextAlign.center,
                ),
                FilledButton(onPressed: onRetry, child: const Text('다시 시도')),
                Text(
                  errorCode(error),
                  style: text.labelSmall?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 문의용 짧은 코드. 오류 종류 이름은 그대로 보이지 않게 숫자로만 나눈다.
/// E1: DB 열기·변환 실패(drift·sqlite), E2: 파일·저장 공간, E9: 그 밖.
String errorCode(Object error) {
  final name = error.runtimeType.toString();
  final code = name.contains('Drift') || name.contains('Sqlite')
      ? 'E1'
      : error is FileSystemException
      ? 'E2'
      : 'E9';
  return '오류 $code';
}
