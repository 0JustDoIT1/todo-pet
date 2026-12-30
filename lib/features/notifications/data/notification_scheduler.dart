import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../pet/ui/pet_cell_image.dart';
import '../domain/notification_rules.dart';

/// 휴대폰 알림 예약·권한. 테스트에서는 가짜로 바꾼다.
abstract interface class NotificationScheduler {
  /// 예약한 알림을 모두 지운다.
  Future<void> cancelAll();

  /// [n]을 [PlannedNotification.at]에 울리게 예약한다. [exact]면 정확한 시각에,
  /// 아니면 휴대폰이 배터리 절약을 위해 최대 1시간까지 늦출 수 있다.
  Future<void> schedule(PlannedNotification n, {required bool exact});

  /// 휴대폰에서 이 앱 알림이 허용돼 있는지.
  Future<bool> isPermitted();

  /// 알림 권한을 묻는다. 허용하면 true. 이미 거절해 휴대폰이 더 묻지 않으면 false.
  Future<bool> requestPermission();

  /// 정확한 시각 알람을 쓸 수 있는지 (Android '알람 및 리마인더' 허용). iOS는 항상 true.
  Future<bool> canScheduleExact();

  /// 휴대폰 설정의 '알람 및 리마인더' 화면을 연다. 돌아오면 끝난다.
  Future<void> requestExactPermission();

  /// 휴대폰 설정의 이 앱 알림 화면을 연다 (권한을 이미 거절했을 때).
  Future<void> openSettings();
}

/// flutter_local_notifications로 예약한다 (PRD 3.9).
/// '알람 및 리마인더'가 허용돼 있으면 정확한 시각에, 아니면 늦어도 되는 방식으로 예약한다.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _ready;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      '할 일 알림',
      channelDescription: '남은 할 일, 습관 연속 기록 알림',
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// 할 일 시각 알림: 정한 시각에 눈에 띄게(화면 위에 잠깐 뜸) 따로 채널을 쓴다.
  static NotificationDetails _timedDetails(String? largeIcon) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          'todo_times',
          '할 일 시각 알림',
          channelDescription: '할 일에 정한 시각 알림',
          importance: Importance.high,
          priority: Priority.high,
          largeIcon: largeIcon == null
              ? null
              : FilePathAndroidBitmap(largeIcon),
        ),
        iOS: const DarwinNotificationDetails(),
      );

  /// 펫 알림 (Phase 4): 할 일 알림과 같은 채널에 펫 그림을 큰 아이콘으로.
  static NotificationDetails _petDetails(String? largeIcon) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders',
          '할 일 알림',
          channelDescription: '남은 할 일, 습관 연속 기록 알림',
          largeIcon: largeIcon == null
              ? null
              : FilePathAndroidBitmap(largeIcon),
        ),
        iOS: const DarwinNotificationDetails(),
      );

  static const _files = MethodChannel('todopet/files');

  /// 펫 시트 경로별 큰 아이콘 파일 경로 (앱을 켤 때마다 한 번 새로 쓰고 다시 쓴다).
  /// 그림 바이트를 알림에 넘기면 알림 플러그인이 예약 목록에 통째로 저장해서,
  /// 알림이 많을 때 다시 짤 때마다 큰 목록을 새로 써 앱이 꺼졌다. 그래서 파일 경로만 넘긴다.
  final _icons = <String, Future<String?>>{};

  Future<String?> _icon(String? asset) {
    if (asset == null || !Platform.isAndroid) return Future.value();
    return _icons[asset] ??= _writeIcon(asset);
  }

  Future<String?> _writeIcon(String asset) async {
    try {
      final dir = await _files.invokeMethod<String>('filesDir');
      if (dir == null) return null;
      final png = await petFirstCellPng(asset, scale: 2);
      final file = File('$dir/notification_icons/${iconFileName(asset)}');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(png, flush: true);
      return file.path;
    } catch (e) {
      debugPrint('알림 아이콘 만들기 실패: ${e.runtimeType}');
      _icons.remove(asset);
      return null;
    }
  }

  /// 펫 시트 경로를 파일 이름 하나로 (assets/pets/dog/stage1_choco.png → dog_stage1_choco.png).
  @visibleForTesting
  static String iconFileName(String asset) {
    final parts = asset.split('/');
    final tail = parts.length >= 2
        ? '${parts[parts.length - 2]}_${parts.last}'
        : parts.last;
    return tail.replaceAll(RegExp(r'[^A-Za-z0-9_.]'), '_');
  }

  /// 처음 쓸 때 한 번만 준비한다. 권한은 여기서 묻지 않는다(홈이 처음 보일 때 묻는다).
  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_paw'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> cancelAll() async {
    await _init();
    await _plugin.cancelAll();
  }

  @override
  Future<void> schedule(PlannedNotification n, {required bool exact}) async {
    await _init();
    await _plugin.zonedSchedule(
      id: n.id,
      // 날짜마다 따로 예약해 반복 규칙이 없으므로, 현지 시각을 같은 순간의 UTC로 넘기면 된다
      // (휴대폰 시간대 이름을 알아낼 필요 없음).
      scheduledDate: tz.TZDateTime.from(n.at, tz.UTC),
      notificationDetails: switch (n.kind) {
        NotificationKind.timed => _timedDetails(await _icon(n.largeIconAsset)),
        NotificationKind.pet => _petDetails(await _icon(n.largeIconAsset)),
        _ => _details,
      },
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      title: n.title,
      body: n.body,
    );
  }

  @override
  Future<bool> isPermitted() async {
    await _init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    final ios = await _ios?.checkPermissions();
    return ios?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  @override
  Future<bool> canScheduleExact() async {
    await _init();
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> requestExactPermission() async {
    await _init();
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> openSettings() async {
    await _init();
    await _android?.openAppNotificationSettings();
  }
}

final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => LocalNotificationScheduler(),
);
