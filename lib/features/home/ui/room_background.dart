import 'package:flutter/material.dart';

import '../../shop/domain/shop_items.dart';

/// 배경 그림 경로 (docs/ART_PROMPTS.md 5장). 그림은 세로 2:3, 위쪽 약 30%가 벽.
String roomBackgroundAsset(String backgroundId) =>
    'assets/backgrounds/$backgroundId.png';

/// 홈 맵의 방. 화면을 채우도록 늘리고(위쪽 기준으로 자름) 픽셀이 흐려지지 않게 그린다.
class RoomBackground extends StatelessWidget {
  const RoomBackground({super.key, this.backgroundId = defaultBackgroundId});

  final String backgroundId;

  @override
  Widget build(BuildContext context) => Image.asset(
    roomBackgroundAsset(backgroundId),
    fit: BoxFit.cover,
    alignment: Alignment.topCenter,
    filterQuality: FilterQuality.none,
  );
}
