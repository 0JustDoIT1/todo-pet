import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// 펫 시트 한 칸 크기 (픽셀).
const _cell = 64;

/// 펫 시트 [assetPath]의 첫 칸(기본 표정)을 [scale]배로 키운 PNG.
/// 홈 위젯 그림과 시각 알림 큰 아이콘에 쓴다. 도트가 흐려지지 않게 미리 크게 만든다.
Future<Uint8List> petFirstCellPng(String assetPath, {int scale = 4}) async {
  final data = await rootBundle.load(assetPath);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final sheet = (await codec.getNextFrame()).image;
  final out = _cell * scale;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    sheet,
    const ui.Rect.fromLTWH(0, 0, _cell * 1.0, _cell * 1.0),
    ui.Rect.fromLTWH(0, 0, out * 1.0, out * 1.0),
    ui.Paint()..filterQuality = ui.FilterQuality.none,
  );
  final image = await recorder.endRecording().toImage(out, out);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  sheet.dispose();
  image.dispose();
  return png!.buffer.asUint8List();
}
