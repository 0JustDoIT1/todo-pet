import 'package:flutter/material.dart';

import '../data/notification_service.dart';

/// 정확한 시각 알람 안내 (PRD 3.9). Android 14부터는 앱이 직접 줄 수 없어 휴대폰 설정의
/// '알람 및 리마인더' 화면으로 보낸다. 이미 허용돼 있으면 아무것도 하지 않는다.
Future<void> promptExactAlarm(
  BuildContext context,
  NotificationService service,
) async {
  if (await service.canScheduleExact()) return;
  if (!context.mounted) return;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('정한 시각에 알림을 받을까요?'),
      content: const Text(
        '휴대폰 설정에서 \'알람 및 리마인더\'를 허용하면 정한 시각에 맞춰 알림이 와요. '
        '허용하지 않으면 최대 1시간 늦게 올 수 있어요.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('나중에'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('허용하러 가기'),
        ),
      ],
    ),
  );
  if (go == true) await service.requestExactPermission();
}
