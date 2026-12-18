import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../pet/ui/pet_cell_image.dart';

/// 휴대폰 홈 위젯과 주고받기. 테스트에서는 가짜로 바꾼다.
abstract interface class WidgetBridge {
  /// 위젯이 있는 플랫폼인지 (지금은 Android만, iOS는 Mac 환경에서 이후).
  bool get supported;

  /// 위젯이 읽을 값을 저장한다. null이면 지운다.
  Future<void> save(String key, String? value);

  /// 펫 시트 [assetPath]의 첫 칸(기본 표정)을 잘라 위젯 그림으로 저장한다.
  /// [accessory]가 있으면 입은 액세서리도 겹쳐 그린다 (PRD 3.27).
  Future<void> savePetImage(
    String key,
    String assetPath, {
    ({String speciesId, int stage, String? accessoryId})? accessory,
  });

  /// 위젯을 다시 그리게 한다.
  Future<void> update();

  /// [times]에 위젯을 다시 그리게 예약한다 (앞서 예약한 것은 바뀐다).
  Future<void> scheduleUpdates(List<DateTime> times);
}

/// home_widget 패키지로 Android 위젯과 주고받는다 (PRD 3.16).
class HomeWidgetBridge implements WidgetBridge {
  /// Android 위젯 클래스 (android/app/src/main/kotlin/.../TodoPetWidgetProvider.kt).
  static const _provider = 'com.justdoit.todopet.TodoPetWidgetProvider';

  @override
  bool get supported => Platform.isAndroid;

  @override
  Future<void> save(String key, String? value) async {
    await HomeWidget.saveWidgetData<String>(key, value);
  }

  @override
  Future<void> savePetImage(
    String key,
    String assetPath, {
    ({String speciesId, int stage, String? accessoryId})? accessory,
  }) async {
    // 위젯이 늘려 그려도 덜 흐리게 4배로 넘긴다.
    final png = await petFirstCellPng(assetPath, accessory: accessory);
    await HomeWidget.saveFile(key, png, extension: 'png');
  }

  @override
  Future<void> update() async {
    await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
  }

  @override
  Future<void> scheduleUpdates(List<DateTime> times) async {
    await HomeWidget.scheduleWidgetUpdates(
      times,
      qualifiedAndroidName: _provider,
    );
  }
}

final widgetBridgeProvider = Provider<WidgetBridge>(
  (ref) => HomeWidgetBridge(),
);
