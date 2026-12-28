import 'package:flutter/material.dart';

import '../../shop/domain/shop_items.dart';

/// 배경 그림 경로 (docs/ART_PROMPTS.md 5장). 256×512: 위쪽 384px이 원래 그림(위 약 30%가 벽),
/// 아래는 바닥 무늬를 이어 붙인 부분이라 길쭉한 화면에서도 바닥이 끊기지 않는다.
String roomBackgroundAsset(String backgroundId, {bool night = false}) =>
    'assets/backgrounds/$backgroundId${night ? '_night' : ''}.png';

/// 홈 맵의 방. 화면 폭에 맞춰 그려 좌우를 자르지 않고, 위쪽을 기준으로 놓는다.
/// 화면이 그림보다 길면 남는 아래는 그림 맨 아래 색으로 채운다.
class RoomBackground extends StatelessWidget {
  const RoomBackground({
    super.key,
    this.backgroundId = defaultBackgroundId,
    this.night = false,
  });

  final String backgroundId;

  /// 밤 그림(불 켜진 방)을 쓸지. 배치는 낮 그림과 같다 (PRD 3.33).
  final bool night;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: roomBottomColor(backgroundId),
    child: Image.asset(
      roomBackgroundAsset(backgroundId, night: night),
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.none,
    ),
  );
}

/// 배경 그림 맨 아래 줄의 평균 색. 그림보다 긴 화면의 남는 부분을 채운다(홈 맵·잠금화면 꾸미기).
Color roomBottomColor(String backgroundId) =>
    _bottomColor[backgroundId] ?? _bottomColor[defaultBackgroundId]!;

const _bottomColor = {
  'bg_default': Color(0xFFFDB0A6),
  'bg_mint': Color(0xFFFABB87),
  'bg_night': Color(0xFFB88BBD),
  'bg_garden': Color(0xFFB9DF66),
  'bg_sakura': Color(0xFFFCBA7C),
  'bg_beach': Color(0xFFEBBBA3),
  'bg_cloud': Color(0xFFF2ECF6),
  // 테마 배경 (Phase 4)
  'bg_cafe': Color(0xFFD07942),
  'bg_camp': Color(0xFFADD063),
  'bg_cabin': Color(0xFF903D23),
  'bg_hanok': Color(0xFFDA7B34),
  // 테마 2차
  'bg_valley': Color(0xFFE48D5A),
  'bg_playroom': Color(0xFFE5D4BE),
  'bg_study': Color(0xFF904524),
  'bg_greenhouse': Color(0xFFF78F62),
};
