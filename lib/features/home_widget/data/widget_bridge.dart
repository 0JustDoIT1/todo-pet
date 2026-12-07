import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

/// 휴대폰 홈 위젯과 주고받기. 테스트에서는 가짜로 바꾼다.
abstract interface class WidgetBridge {
  /// 위젯이 있는 플랫폼인지 (지금은 Android만, iOS는 Mac 환경에서 이후).
  bool get supported;

  /// 위젯이 읽을 값을 저장한다. null이면 지운다.
  Future<void> save(String key, String? value);

  /// 펫 시트 [assetPath]의 첫 칸(기본 표정)을 잘라 위젯 그림으로 저장한다.
  Future<void> savePetImage(String key, String assetPath);

  /// 위젯을 다시 그리게 한다.
  Future<void> update();

  /// [times]에 위젯을 다시 그리게 예약한다 (앞서 예약한 것은 바뀐다).
  Future<void> scheduleUpdates(List<DateTime> times);
}

/// home_widget 패키지로 Android 위젯과 주고받는다 (PRD 3.16).
class HomeWidgetBridge implements WidgetBridge {
  /// Android 위젯 클래스 (android/app/src/main/kotlin/.../TodoPetWidgetProvider.kt).
  static const _provider = 'com.justdoit.todopet.TodoPetWidgetProvider';

  /// 시트 한 칸 크기와 위젯에 넘길 배율. 위젯이 늘려 그려도 덜 흐리게 미리 크게 만든다.
  static const _cell = 64;
  static const _scale = 4;

  @override
  bool get supported => Platform.isAndroid;

  @override
  Future<void> save(String key, String? value) async {
    await HomeWidget.saveWidgetData<String>(key, value);
  }

  @override
  Future<void> savePetImage(String key, String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final sheet = (await codec.getNextFrame()).image;
    const out = _cell * _scale;
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      sheet,
      const ui.Rect.fromLTWH(0, 0, _cell * 1.0, _cell * 1.0),
      const ui.Rect.fromLTWH(0, 0, out * 1.0, out * 1.0),
      ui.Paint()..filterQuality = ui.FilterQuality.none,
    );
    final image = await recorder.endRecording().toImage(out, out);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    sheet.dispose();
    image.dispose();
    await HomeWidget.saveFile(key, png!.buffer.asUint8List(), extension: 'png');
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
