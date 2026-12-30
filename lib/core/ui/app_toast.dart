import 'package:flutter/material.dart';

import 'app_theme.dart';

/// 토스트 종류: 아이콘만 다르다.
enum ToastKind {
  /// 안내 (발바닥)
  info,

  /// 좋은 소식 (하트)
  done,

  /// 실패·막힘 (느낌표)
  error,
}

/// 앱 토스트: 종이 카드 모양 + 왼쪽 작은 아이콘, 살짝 비쳐서 아래를 덜 가린다.
/// 바탕·테두리·모양은 테마의 snackBarTheme(`app_theme.dart`)이 정한다.
SnackBar appToast(String text, {ToastKind kind = ToastKind.info}) => SnackBar(
  duration: const Duration(seconds: 2),
  content: _ToastBody(text: text, kind: kind),
);

/// 지금 토스트를 닫고 새 토스트를 띄운다.
void showToast(
  BuildContext context,
  String text, {
  ToastKind kind = ToastKind.info,
}) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(appToast(text, kind: kind));

class _ToastBody extends StatelessWidget {
  const _ToastBody({required this.text, required this.kind});

  final String text;
  final ToastKind kind;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final icon = switch (kind) {
      ToastKind.info => Icons.pets,
      ToastKind.done => Icons.favorite,
      ToastKind.error => Icons.error_outline,
    };
    return Row(
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: p.pink),
        Expanded(child: Text(text)),
      ],
    );
  }
}
