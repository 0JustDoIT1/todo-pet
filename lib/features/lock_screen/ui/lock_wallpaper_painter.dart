import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../home/ui/room_background.dart';
import '../../pet/ui/pet_cell_image.dart';
import '../../pet/ui/pet_sprite.dart';
import '../data/lock_wallpaper_service.dart';
import '../domain/lock_wallpaper_rules.dart';

/// 잠금화면 그림 (PRD 3.19): 장착한 방 배경을 정수 배율로 화면 폭에 맞추고, 위쪽에 진한 색을 옅게 덮어
/// 시계가 잘 보이게 한 뒤, 바닥에 함께하는 펫이 자는 모습(모션 시트 '잠' 칸)을 정수 배율로 그린다.
Future<Uint8List> renderLockWallpaper(
  LockWallpaperArt art,
  int width,
  int height,
) async {
  final layout = LockWallpaperRules.layout(width, height);
  final bg = await _loadImage(roomBackgroundAsset(art.backgroundId));
  final sheet = await _loadImage(
    petMovesSheetPath(
      speciesId: art.speciesId,
      stage: art.stage,
      skinId: art.skinId,
    ),
  );
  final pixel = ui.Paint()..filterQuality = ui.FilterQuality.none;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final w = width.toDouble();
  final h = height.toDouble();

  // 그림보다 긴 화면의 남는 아래쪽
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, w, h),
    ui.Paint()..color = roomBottomColor(art.backgroundId),
  );
  final s = layout.backgroundScale.toDouble();
  canvas.drawImageRect(
    bg,
    ui.Rect.fromLTWH(0, 0, bg.width.toDouble(), bg.height.toDouble()),
    ui.Rect.fromLTWH(
      layout.backgroundLeft.toDouble(),
      0,
      bg.width * s,
      bg.height * s,
    ),
    pixel,
  );

  // 시계 자리: 휴대폰 잠금화면 시계는 보통 흰 글씨라, 위에서부터 진한 갈색(app_theme.dart ink)을
  // 옅게 덮어 시계가 잘 보이게 한다.
  final fade = layout.fadeHeight.toDouble();
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, w, fade),
    ui.Paint()
      ..shader = ui.Gradient.linear(
        ui.Offset.zero,
        ui.Offset(0, fade),
        const [
          ui.Color(0x735B4037),
          ui.Color(0x405B4037),
          ui.Color(0x005B4037),
        ],
        const [0, 0.5, 1],
      ),
  );

  // 펫 그림자와 자는 펫
  const cell = LockWallpaperRules.petCell;
  final size = (cell * layout.petScale).toDouble();
  final left = layout.petLeft.toDouble();
  final top = layout.petTop.toDouble();
  canvas.drawOval(
    ui.Rect.fromCenter(
      center: ui.Offset(left + size / 2, top + size * 0.9),
      width: size * 0.72,
      height: size * 0.12,
    ),
    ui.Paint()..color = const ui.Color(0x1F3E2723),
  );
  canvas.drawImageRect(
    sheet,
    ui.Rect.fromLTWH(
      MoveCell.sleep.index * cell.toDouble(),
      0,
      cell.toDouble(),
      cell.toDouble(),
    ),
    ui.Rect.fromLTWH(left, top, size, size),
    pixel,
  );
  // 입은 액세서리 (PRD 3.27): 자는 칸이라 목 액세서리는 숨는다
  await drawPetAccessory(
    canvas,
    speciesId: art.speciesId,
    stage: art.stage,
    accessoryId: art.accessoryId,
    cellIndex: petSheetCells + MoveCell.sleep.index,
    dst: ui.Rect.fromLTWH(left, top, size, size),
  );

  final image = await recorder.endRecording().toImage(width, height);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  bg.dispose();
  sheet.dispose();
  image.dispose();
  return png!.buffer.asUint8List();
}

Future<ui.Image> _loadImage(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  return (await codec.getNextFrame()).image;
}
