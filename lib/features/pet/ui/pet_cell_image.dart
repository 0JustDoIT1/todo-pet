import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../shop/domain/pet_wear.dart';
import '../domain/accessory_anchors.dart';

/// 펫 시트 한 칸 크기 (픽셀).
const _cell = 64;

/// 펫 시트 [assetPath]의 첫 칸(기본 표정)을 [scale]배로 키운 PNG.
/// 홈 위젯 그림과 시각 알림 큰 아이콘에 쓴다. 도트가 흐려지지 않게 미리 크게 만든다.
/// [accessory]가 있으면 입은 액세서리도 겹쳐 그린다 (PRD 3.27).
Future<Uint8List> petFirstCellPng(
  String assetPath, {
  int scale = 4,
  ({String speciesId, int stage, String? accessoryId})? accessory,
}) async {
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
  if (accessory != null) {
    await drawPetAccessory(
      canvas,
      speciesId: accessory.speciesId,
      stage: accessory.stage,
      accessoryId: accessory.accessoryId,
      cellIndex: 0,
      dst: ui.Rect.fromLTWH(0, 0, out * 1.0, out * 1.0),
    );
  }
  final image = await recorder.endRecording().toImage(out, out);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  sheet.dispose();
  image.dispose();
  return png!.buffer.asUint8List();
}

/// 펫 칸이 그려진 [dst]에 입은 액세서리를 겹쳐 그린다. 자리 규칙은 `PetSprite`와 같다
/// (머리: 아래 25%가 머리에 묻히게, 목: 그림 위 30%가 목 줄에 오게). [cellIndex]는 기본 시트 0~7, 모션 시트 8~11.
Future<void> drawPetAccessory(
  ui.Canvas canvas, {
  required String speciesId,
  required int stage,
  required String? accessoryId,
  required int cellIndex,
  required ui.Rect dst,
}) async {
  final acc = accessoryById(accessoryId);
  if (acc == null || !accessoryArtReady.contains(acc.id)) return;
  final cells = accessoryAnchors[speciesId]?[stage.clamp(1, 3)];
  if (cells == null || cellIndex >= cells.length) return;
  final a = cells[cellIndex];
  final head = acc.slot == AccessorySlot.head;
  final base = head ? a.hw : a.nw;
  if (base <= 0) return;
  final data = await rootBundle.load(acc.asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final img = (await codec.getNextFrame()).image;
  final k = dst.width / _cell;
  final w = base * acc.scale * k;
  final h = w * img.height / img.width;
  final cx = dst.left + (head ? a.hx : a.nx) * k;
  final y = dst.top + (head ? a.hy : a.ny) * k;
  canvas.drawImageRect(
    img,
    ui.Rect.fromLTWH(0, 0, img.width * 1.0, img.height * 1.0),
    ui.Rect.fromLTWH(cx - w / 2, y - h * (head ? 0.75 : 0.3), w, h),
    ui.Paint()..filterQuality = ui.FilterQuality.none,
  );
  img.dispose();
}
